"""Servicio de auto-registro horario de lecturas predichas ante ausencia de señal de sensores.

Durante el horario operativo de la piscina (por defecto 08:00 a 20:00), revisa
periódicamente si ya pasó cada hora en punto (+ margen de gracia configurable,
por defecto 5 minutos) sin recibir ninguna lectura de los sensores físicos.

Cuando falta una hora:
  1. Calcula los valores predichos de pH, turbidez y temperatura para esa hora
     exacta (`HH:00`) combinando las lecturas reales del día y el perfil histórico
     de los últimos 30 días (`pronostico_sensores.estimar_valor`).
  2. Registra la lectura en `medicion` marcada con `origen = 'predicha'`.
  3. Recalcula `resumen_diario` y actualiza la predicción LSTM de químicos.
  4. Notifica al administrador (con cooldown) que la lectura fue registrada por
     predicción debido a falta de señal de los sensores.

Si posteriormente los sensores envían una lectura real para esa misma hora,
el endpoint `POST /lecturas` reemplaza la lectura predicha por la real.
"""
from __future__ import annotations

import threading
from datetime import date, datetime, time, timedelta
from typing import Any, Dict, List, Optional

from ..config import settings
from ..db import get_connection, get_dict_cursor
from .notificacion_service import notificar_sensor_desconectado
from .piscina_service import (
    _modulo_pronostico,
    correr_prediccion,
    obtener_o_crear_jornada_hoy,
    obtener_perfil_historico,
    recalcular_resumen,
)

VALORES_DEFECTO = {"ph": 7.2, "turbidez": 2.0, "temperatura": 26.0}

_registro_lock = threading.Lock()
_columna_lock = threading.Lock()
_columna_origen_verificada = False

_stop_event = threading.Event()
_worker_thread: Optional[threading.Thread] = None

_estado_servicio: Dict[str, Any] = {
    "ultima_verificacion": None,
    "ultimo_registro": None,
    "ultimo_error": None,
    "ultimas_horas_registradas": [],
}


def asegurar_columna_origen(conn) -> bool:
    """Garantiza que la tabla `medicion` tenga la columna `origen` (`sensor` | `predicha`)."""
    global _columna_origen_verificada
    if _columna_origen_verificada:
        return True
    with _columna_lock:
        if _columna_origen_verificada:
            return True
        try:
            cur = conn.cursor()
            cur.execute(
                """
                ALTER TABLE medicion
                ADD COLUMN IF NOT EXISTS origen VARCHAR(20) NOT NULL DEFAULT 'sensor'
                """
            )
            conn.commit()
            cur.close()
            _columna_origen_verificada = True
            return True
        except Exception as exc:
            try:
                conn.rollback()
            except Exception:
                pass
            print(f"⚠️ [AutoRegistro] No se pudo verificar/crear columna `origen` en medicion: {exc}")
            return False


def _a_datetime_naive(valor) -> Optional[datetime]:
    if valor is None:
        return None
    if isinstance(valor, datetime):
        return valor.replace(tzinfo=None)
    if isinstance(valor, str):
        try:
            return datetime.fromisoformat(valor.replace("Z", "")).replace(tzinfo=None)
        except ValueError:
            return None
    return None


def _hora_cubierta(
    mediciones: List[Dict[str, Any]],
    hora_objetivo: datetime,
    tolerancia_previa_seg: int = 300,
) -> bool:
    """Indica si ya existe una lectura (real o predicha) cubriendo la hora `hora_objetivo`."""
    for m in mediciones:
        t = _a_datetime_naive(m.get("fecha_hora"))
        if t is None or t.date() != hora_objetivo.date():
            continue
        if t.hour == hora_objetivo.hour:
            return True
        # Contemplar leve adelanto de reloj del ESP32 (p.ej. 09:57 para la lectura de 10:00)
        if 0 <= (hora_objetivo - t).total_seconds() <= tolerancia_previa_seg:
            return True
    return False


def calcular_lectura_predicha(
    mediciones_reales: List[Dict[str, Any]],
    momento: datetime,
    perfiles: Optional[Dict[str, Dict[int, float]]] = None,
) -> Dict[str, float]:
    """Calcula pH, turbidez y temperatura predichos para `momento`."""
    perfiles = perfiles or {}
    mod = _modulo_pronostico()
    resultado: Dict[str, float] = {}

    for var, decimales, (lo, hi) in (
        ("ph", 2, (0.0, 14.0)),
        ("turbidez", 2, (0.0, 1000.0)),
        ("temperatura", 1, (0.0, 50.0)),
    ):
        valor = None
        if mod is not None:
            est = mod.estimar_valor(mediciones_reales, var, momento, perfil=perfiles.get(var))
            if est and est.get("valor") is not None:
                valor = float(est["valor"])
        if valor is None:
            valor = float(VALORES_DEFECTO[var])
        valor = min(hi, max(lo, valor))
        resultado[var] = round(valor, decimales)

    return resultado


def _obtener_o_crear_jornada_fecha(conn, fecha_obj: date) -> int:
    if fecha_obj == date.today():
        return obtener_o_crear_jornada_hoy(conn)
    cur = conn.cursor()
    cur.execute(
        "SELECT id_jornada FROM jornada WHERE fecha = %s ORDER BY id_jornada DESC LIMIT 1",
        (fecha_obj,),
    )
    row = cur.fetchone()
    if row:
        cur.close()
        return row[0]
    cur.execute("INSERT INTO jornada (fecha) VALUES (%s) RETURNING id_jornada", (fecha_obj,))
    id_jornada = cur.fetchone()[0]
    conn.commit()
    cur.close()
    return id_jornada


def verificar_y_registrar_horas_faltantes(
    ahora: Optional[datetime] = None,
    conn=None,
    notificar: bool = True,
    recalcular: bool = True,
    hora_especifica: Optional[int] = None,
    forzar: bool = False,
    hora_inicio: Optional[int] = None,
    hora_fin: Optional[int] = None,
    gracia_minutos: Optional[int] = None,
) -> Dict[str, Any]:
    """Verifica las horas vencidas de hoy y registra las lecturas predichas faltantes.

    Parámetros:
      - `ahora`: fecha/hora de referencia (por defecto `datetime.now()`).
      - `hora_especifica`: si se indica (0..23), evalúa únicamente esa hora.
      - `forzar`: ignora los minutos de gracia para horas <= `ahora.hour` (o `hora_especifica`).
      - `notificar`: envía alerta por correo al administrador cuando se registra una hora predicha.
      - `recalcular`: recalcula `resumen_diario` y actualiza la predicción LSTM tras insertar.
    """
    ahora = (ahora or datetime.now()).replace(tzinfo=None)
    fecha_hoy = ahora.date()
    h_ini = settings.AUTO_REGISTRO_HORA_INICIO if hora_inicio is None else hora_inicio
    h_fin = settings.AUTO_REGISTRO_HORA_FIN if hora_fin is None else hora_fin
    gracia = settings.AUTO_REGISTRO_GRACIA_MINUTOS if gracia_minutos is None else gracia_minutos

    if hora_especifica is not None:
        if not (0 <= int(hora_especifica) <= 23):
            raise ValueError("hora_especifica debe estar entre 0 y 23")
        horas_candidatas = [int(hora_especifica)]
    else:
        horas_candidatas = []
        for h in range(h_ini, h_fin + 1):
            momento_h = datetime.combine(fecha_hoy, time(hour=h, minute=0))
            disparo = momento_h if forzar else (momento_h + timedelta(minutes=gracia))
            if ahora >= disparo:
                horas_candidatas.append(h)

    _estado_servicio["ultima_verificacion"] = ahora.isoformat()

    if not horas_candidatas:
        return {
            "fecha": fecha_hoy.isoformat(),
            "id_jornada": None,
            "horas_evaluadas": [],
            "registradas": [],
            "total_registradas": 0,
            "mensaje": "Aún no hay horas vencidas dentro del horario operativo",
        }

    with _registro_lock:
        cerrar_conn = conn is None
        if conn is None:
            conn = get_connection()
        if conn is None:
            _estado_servicio["ultimo_error"] = "No se pudo conectar a la base de datos"
            return {
                "fecha": fecha_hoy.isoformat(),
                "id_jornada": None,
                "horas_evaluadas": horas_candidatas,
                "registradas": [],
                "total_registradas": 0,
                "error": "No se pudo conectar a la base de datos",
            }

        try:
            tiene_origen = asegurar_columna_origen(conn)
            id_jornada = _obtener_o_crear_jornada_fecha(conn, fecha_hoy)

            cur = get_dict_cursor(conn)
            if tiene_origen:
                cur.execute(
                    """
                    SELECT id_medicion, fecha_hora, ph, turbidez, temperatura,
                           COALESCE(origen, 'sensor') AS origen
                    FROM medicion
                    WHERE id_jornada = %s
                    ORDER BY fecha_hora ASC
                    """,
                    (id_jornada,),
                )
            else:
                cur.execute(
                    """
                    SELECT id_medicion, fecha_hora, ph, turbidez, temperatura
                    FROM medicion
                    WHERE id_jornada = %s
                    ORDER BY fecha_hora ASC
                    """,
                    (id_jornada,),
                )
            mediciones = [dict(r) for r in cur.fetchall()]
            cur.close()

            mediciones_reales = [
                m for m in mediciones if (m.get("origen") or "sensor") != "predicha"
            ]

            horas_faltantes: List[int] = []
            for h in horas_candidatas:
                momento_h = datetime.combine(fecha_hoy, time(hour=h, minute=0))
                if not _hora_cubierta(mediciones, momento_h):
                    horas_faltantes.append(h)

            if not horas_faltantes:
                _estado_servicio["ultimo_error"] = None
                return {
                    "fecha": fecha_hoy.isoformat(),
                    "id_jornada": id_jornada,
                    "horas_evaluadas": horas_candidatas,
                    "registradas": [],
                    "total_registradas": 0,
                    "mensaje": "Todas las horas evaluadas ya cuentan con lectura registrada",
                }

            perfiles = obtener_perfil_historico(conn)
            registradas: List[Dict[str, Any]] = []

            cur = conn.cursor()
            for h in horas_faltantes:
                momento_h = datetime.combine(fecha_hoy, time(hour=h, minute=0, second=0))
                vals = calcular_lectura_predicha(mediciones_reales, momento_h, perfiles=perfiles)
                if tiene_origen:
                    cur.execute(
                        """
                        INSERT INTO medicion (id_jornada, fecha_hora, ph, turbidez, temperatura, origen)
                        VALUES (%s, %s, %s, %s, %s, 'predicha')
                        RETURNING id_medicion
                        """,
                        (id_jornada, momento_h, vals["ph"], vals["turbidez"], vals["temperatura"]),
                    )
                else:
                    cur.execute(
                        """
                        INSERT INTO medicion (id_jornada, fecha_hora, ph, turbidez, temperatura)
                        VALUES (%s, %s, %s, %s, %s)
                        RETURNING id_medicion
                        """,
                        (id_jornada, momento_h, vals["ph"], vals["turbidez"], vals["temperatura"]),
                    )
                id_medicion = cur.fetchone()[0]
                registro = {
                    "id_medicion": id_medicion,
                    "fecha_hora": momento_h.isoformat(),
                    "hora": f"{h:02d}:00",
                    "ph": vals["ph"],
                    "turbidez": vals["turbidez"],
                    "temperatura": vals["temperatura"],
                    "origen": "predicha",
                }
                registradas.append(registro)
                mediciones.append({**registro, "fecha_hora": momento_h})
            conn.commit()
            cur.close()

            resumen = None
            prediccion = None
            error_lstm = None
            if recalcular:
                try:
                    resumen = recalcular_resumen(conn, id_jornada)
                    prediccion, error_lstm = correr_prediccion(conn, id_jornada, resumen or {})
                except Exception as exc:
                    try:
                        conn.rollback()
                    except Exception:
                        pass
                    error_lstm = str(exc)

            horas_txt = ", ".join(r["hora"] for r in registradas)
            print(
                f"🤖 [AutoRegistro] Sensores sin lectura en {fecha_hoy}: "
                f"registrada(s) lectura(s) predicha(s) para {horas_txt} (id_jornada={id_jornada})"
            )

            _estado_servicio["ultimo_registro"] = ahora.isoformat()
            _estado_servicio["ultimas_horas_registradas"] = [r["hora"] for r in registradas]
            _estado_servicio["ultimo_error"] = None

            if notificar:
                ultima = registradas[-1]
                try:
                    notificar_sensor_desconectado(
                        clave_falla=f"auto_registro_predicha_{fecha_hoy.isoformat()}_{ultima['hora']}",
                        sensor_nombre="Estación de Sensores ESP32 (pH, Turbidez y Temperatura)",
                        motivo=f"Sin lectura a las {horas_txt} — registrada lectura predicha automáticamente",
                        detalle=(
                            f"No se recibió señal ni lectura de los sensores físicos para la(s) hora(s) {horas_txt}. "
                            f"El sistema registró automáticamente los valores predichos "
                            f"(última hora {ultima['hora']}: pH {ultima['ph']}, "
                            f"Turbidez {ultima['turbidez']} NTU, Temperatura {ultima['temperatura']} °C) "
                            "para mantener la continuidad del monitoreo y de la predicción LSTM."
                        ),
                    )
                except Exception as exc:
                    print(f"⚠️ [AutoRegistro] No se pudo enviar notificación: {exc}")

            resp: Dict[str, Any] = {
                "fecha": fecha_hoy.isoformat(),
                "id_jornada": id_jornada,
                "horas_evaluadas": horas_candidatas,
                "registradas": registradas,
                "total_registradas": len(registradas),
                "resumen_actualizado": resumen,
                "prediccion": prediccion,
            }
            if error_lstm:
                resp["advertencia_lstm"] = error_lstm
            return resp
        except Exception as exc:
            try:
                conn.rollback()
            except Exception:
                pass
            _estado_servicio["ultimo_error"] = str(exc)
            print(f"⚠️ [AutoRegistro] Error en verificación horaria: {exc}")
            raise
        finally:
            if cerrar_conn:
                conn.close()


def reemplazar_predicha_si_existe(conn, id_jornada: int, fecha_hora_real: datetime) -> int:
    """Si llega una lectura real del sensor en una hora que ya tenía registro `predicha`,
    elimina el registro predicho de esa hora para evitar duplicados y priorizar el dato real."""
    if not asegurar_columna_origen(conn):
        return 0
    dt_real = _a_datetime_naive(fecha_hora_real)
    if dt_real is None:
        return 0
    try:
        cur = get_dict_cursor(conn)
        cur.execute(
            """
            SELECT id_medicion, fecha_hora
            FROM medicion
            WHERE id_jornada = %s AND origen = 'predicha'
            """,
            (id_jornada,),
        )
        ids_a_borrar = []
        for row in cur.fetchall():
            t = _a_datetime_naive(row.get("fecha_hora"))
            if t is not None and t.date() == dt_real.date() and t.hour == dt_real.hour:
                ids_a_borrar.append(row["id_medicion"])
        cur.close()
        if not ids_a_borrar:
            return 0
        cur2 = conn.cursor()
        cur2.execute("DELETE FROM medicion WHERE id_medicion = ANY(%s)", (ids_a_borrar,))
        conn.commit()
        cur2.close()
        return len(ids_a_borrar)
    except Exception as exc:
        try:
            conn.rollback()
        except Exception:
            pass
        print(f"⚠️ [AutoRegistro] No se pudo reemplazar lectura predicha previa: {exc}")
        return 0


def _loop_auto_registro():
    # Breve espera inicial para no retrasar el arranque del servidor FastAPI
    if _stop_event.wait(timeout=5.0):
        return
    intervalo = max(15, int(settings.AUTO_REGISTRO_INTERVALO_SEG))
    while not _stop_event.is_set():
        try:
            verificar_y_registrar_horas_faltantes()
        except Exception as exc:
            print(f"⚠️ [AutoRegistro] Excepción en ciclo horario: {exc}")
        if _stop_event.wait(timeout=intervalo):
            break


def iniciar_auto_registro_background():
    """Inicia el hilo en segundo plano que vigila las lecturas horarias faltantes."""
    global _worker_thread
    if not settings.AUTO_REGISTRO_PREDICHA_ENABLED:
        print("ℹ️ [AutoRegistro] Deshabilitado por configuración (AUTO_REGISTRO_PREDICHA_ENABLED=false).")
        return
    if _worker_thread is not None and _worker_thread.is_alive():
        return
    _stop_event.clear()
    _worker_thread = threading.Thread(
        target=_loop_auto_registro,
        name="auto-registro-predicha",
        daemon=True,
    )
    _worker_thread.start()
    print(
        f"🤖 [AutoRegistro] Vigilancia horaria activa "
        f"({settings.AUTO_REGISTRO_HORA_INICIO:02d}:00-{settings.AUTO_REGISTRO_HORA_FIN:02d}:00, "
        f"gracia {settings.AUTO_REGISTRO_GRACIA_MINUTOS} min, chequeo cada {settings.AUTO_REGISTRO_INTERVALO_SEG}s)."
    )


def detener_auto_registro_background():
    """Detiene limpiamente el hilo de vigilancia horaria."""
    global _worker_thread
    _stop_event.set()
    if _worker_thread is not None and _worker_thread.is_alive():
        _worker_thread.join(timeout=3.0)
    _worker_thread = None


def obtener_estado_auto_registro(conn=None) -> Dict[str, Any]:
    """Devuelve el estado y estadísticas del auto-registro horario para hoy."""
    predichas_hoy: List[str] = []
    cerrar_conn = conn is None
    if conn is None:
        conn = get_connection()
    if conn is not None:
        try:
            tiene_origen = asegurar_columna_origen(conn)
            cur = get_dict_cursor(conn)
            cur.execute(
                "SELECT id_jornada FROM jornada WHERE fecha = %s ORDER BY id_jornada DESC LIMIT 1",
                (date.today(),),
            )
            row = cur.fetchone()
            if row and tiene_origen:
                cur.execute(
                    """
                    SELECT fecha_hora
                    FROM medicion
                    WHERE id_jornada = %s AND origen = 'predicha'
                    ORDER BY fecha_hora ASC
                    """,
                    (row["id_jornada"],),
                )
                for r in cur.fetchall():
                    t = _a_datetime_naive(r.get("fecha_hora"))
                    if t is not None:
                        predichas_hoy.append(t.strftime("%H:%M"))
            cur.close()
        except Exception:
            try:
                conn.rollback()
            except Exception:
                pass
        finally:
            if cerrar_conn:
                conn.close()

    return {
        "habilitado": settings.AUTO_REGISTRO_PREDICHA_ENABLED,
        "activo": _worker_thread is not None and _worker_thread.is_alive(),
        "hora_inicio": settings.AUTO_REGISTRO_HORA_INICIO,
        "hora_fin": settings.AUTO_REGISTRO_HORA_FIN,
        "gracia_minutos": settings.AUTO_REGISTRO_GRACIA_MINUTOS,
        "intervalo_segundos": settings.AUTO_REGISTRO_INTERVALO_SEG,
        "predichas_hoy": predichas_hoy,
        "total_predichas_hoy": len(predichas_hoy),
        **_estado_servicio,
    }
