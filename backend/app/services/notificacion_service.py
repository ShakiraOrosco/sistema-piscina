"""Servicio de notificación por correo electrónico al Administrador ante desconexión o falla de sensores IoT.

Cuando el sistema detecta que un sensor (pH, Turbidez, Temperatura o el nodo ESP32) está desconectado
(`sin_conexion`, `sin_dato` o `fuera_rango`), envía un correo electrónico a todos los usuarios con rol
Administrador (`ADM`) activos en la base de datos (y a `ALERT_EMAIL_TO` si está configurado en `.env`).

Incluye control de enfriamiento (cooldown) por sensor para evitar el envío repetido de correos durante
el mismo incidente, y despacho en segundo plano (background thread) para no bloquear las peticiones HTTP.
"""
from __future__ import annotations

import smtplib
import threading
import time
from datetime import datetime
from email.message import EmailMessage
from typing import Any, Dict, List, Optional

from ..config import settings
from ..db import get_connection, get_dict_cursor
from ..routers.auditoria import registrar_log

_alert_lock = threading.Lock()
_ultimas_notificaciones: Dict[str, float] = {}
_historial_notificaciones: List[Dict[str, Any]] = []


def obtener_correos_administradores() -> List[str]:
    """Obtiene la lista de correos electrónicos de los administradores activos en la BD y `.env`."""
    correos: List[str] = []

    conn = get_connection()
    if conn is not None:
        try:
            cur = get_dict_cursor(conn)
            cur.execute(
                """
                SELECT DISTINCT correo
                FROM usuario
                WHERE sigla_rol = 'ADM' AND activo = TRUE AND correo IS NOT NULL
                ORDER BY correo ASC
                """
            )
            for row in cur.fetchall():
                c = (row.get("correo") or "").strip()
                if c and c not in correos:
                    correos.append(c)
            cur.close()
        except Exception as exc:
            print(f"⚠️ [Notificaciones] Error consultando administradores en BD: {exc}")
        finally:
            conn.close()

    for extra in (settings.ALERT_EMAIL_TO, settings.SMTP_USER):
        if extra:
            for item in extra.split(","):
                c = item.strip()
                if c and c not in correos:
                    correos.append(c)

    return correos


def enviar_correo_sensor_desconectado(
    sensor_nombre: str,
    motivo: str,
    detalle: str,
    valor_estimado: Optional[float] = None,
    ultima_lectura: Optional[str] = None,
    destinatarios: Optional[List[str]] = None,
) -> Dict[str, Any]:
    """Envía un correo electrónico al administrador indicando la desconexión o falla del sensor."""
    lista_destinos = destinatarios if destinatarios is not None else obtener_correos_administradores()
    if not lista_destinos:
        return {"enviado": False, "error": "No se encontraron correos de administrador configurados", "destinatarios": []}

    fecha_str = datetime.now().strftime("%d/%m/%Y %H:%M:%S")
    asunto = f"⚠️ Alerta IoT: {sensor_nombre} desconectado - Piscina Playa Azul"

    linea_estimado_txt = (
        f"• Valor estimado de respaldo en uso: {valor_estimado:.2f}\n"
        if valor_estimado is not None
        else ""
    )
    linea_ultima_txt = (
        f"• Última lectura válida registrada: {ultima_lectura}\n"
        if ultima_lectura
        else ""
    )

    cuerpo_texto = (
        f"Estimado Administrador,\n\n"
        f"El Sistema de Monitoreo y Dosificación de la Piscina Olímpica Playa Azul ha detectado "
        f"que un sensor se encuentra desconectado o sin comunicación válida.\n\n"
        f"DETALLES DEL INCIDENTE:\n"
        f"• Dispositivo afectado: {sensor_nombre}\n"
        f"• Estado detectado: {motivo}\n"
        f"• Fecha y hora de detección: {fecha_str}\n"
        f"{linea_ultima_txt}"
        f"{linea_estimado_txt}\n"
        f"Descripción:\n"
        f"{detalle}\n\n"
        f"Acción recomendada:\n"
        f"Por favor verifique la conexión física de la sonda al módulo ESP32, la alimentación eléctrica "
        f"y la conectividad Wi-Fi de la estación de monitoreo en la piscina.\n"
    )

    fila_ultima_html = (
        f"""
        <tr>
            <td style="padding: 8px 0; color: #64748b;"><strong>Última lectura válida:</strong></td>
            <td style="padding: 8px 0; color: #0f172a;">{ultima_lectura}</td>
        </tr>
        """
        if ultima_lectura
        else ""
    )
    fila_estimado_html = (
        f"""
        <tr>
            <td style="padding: 8px 0; color: #64748b;"><strong>Valor estimado en uso:</strong></td>
            <td style="padding: 8px 0; color: #d97706; font-weight: bold;">{valor_estimado:.2f} (~est.)</td>
        </tr>
        """
        if valor_estimado is not None
        else ""
    )

    cuerpo_html = f"""
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e2e8f0; border-radius: 12px; overflow: hidden;">
        <div style="background-color: #dc2626; color: #ffffff; padding: 18px 24px;">
            <h2 style="margin: 0; font-size: 18px;">⚠️ Alerta de Sensor Desconectado - Piscina Playa Azul</h2>
        </div>
        <div style="padding: 24px; background-color: #ffffff; color: #1e293b;">
            <p style="margin-top: 0; font-size: 14px; line-height: 1.5;">
                Estimado <strong>Administrador</strong>, el sistema de monitoreo IoT ha detectado una desconexión o interrupción en la lectura de sensores:
            </p>
            <table style="width: 100%; border-collapse: collapse; font-size: 14px; margin: 16px 0;">
                <tr>
                    <td style="padding: 8px 0; color: #64748b; width: 42%;"><strong>Sensor / Dispositivo:</strong></td>
                    <td style="padding: 8px 0; color: #0f172a; font-weight: bold;">{sensor_nombre}</td>
                </tr>
                <tr>
                    <td style="padding: 8px 0; color: #64748b;"><strong>Estado detectado:</strong></td>
                    <td style="padding: 8px 0; color: #dc2626; font-weight: bold;">{motivo}</td>
                </tr>
                <tr>
                    <td style="padding: 8px 0; color: #64748b;"><strong>Fecha y Hora:</strong></td>
                    <td style="padding: 8px 0; color: #0f172a;">{fecha_str}</td>
                </tr>
                {fila_ultima_html}
                {fila_estimado_html}
            </table>
            <div style="background-color: #fef2f2; border-left: 4px solid #dc2626; padding: 12px 16px; border-radius: 4px; font-size: 14px; color: #7f1d1d;">
                <strong>Detalle de lo sucedido:</strong><br/>
                {detalle}
            </div>
            <div style="margin-top: 16px; background-color: #f8fafc; border: 1px solid #e2e8f0; padding: 12px 16px; border-radius: 6px; font-size: 13px; color: #334155;">
                <strong>Acción recomendada:</strong> Verifique la conexión física de la sonda en el nodo ESP32, su alimentación eléctrica y la señal Wi-Fi del área de piscina.
            </div>
            <p style="margin-top: 20px; margin-bottom: 0; font-size: 12px; color: #94a3b8;">
                Notificación automática del Sistema Inteligente de Monitoreo y Dosificación — Piscina Olímpica Playa Azul.
            </p>
        </div>
    </div>
    """

    if not settings.SMTP_HOST or not settings.SMTP_FROM:
        print("\n=======================================================")
        print(f"📧 [ALERTA SENSOR DESCONECTADO] SMTP no configurado en .env")
        print(f"👉 Para: {', '.join(lista_destinos)}")
        print(f"👉 Asunto: {asunto}")
        print(f"👉 Detalle: {detalle}")
        print("=======================================================\n")
        return {"enviado": False, "modo": "consola", "destinatarios": lista_destinos}

    try:
        mensaje = EmailMessage()
        mensaje["Subject"] = asunto
        mensaje["From"] = settings.SMTP_FROM
        mensaje["To"] = ", ".join(lista_destinos)
        mensaje.set_content(cuerpo_texto)
        mensaje.add_alternative(cuerpo_html, subtype="html")

        with smtplib.SMTP(settings.SMTP_HOST, settings.SMTP_PORT, timeout=10) as servidor:
            if settings.SMTP_USE_TLS:
                servidor.starttls()
            if settings.SMTP_USER:
                servidor.login(settings.SMTP_USER, settings.SMTP_PASSWORD)
            servidor.send_message(mensaje)

        print(f"📧 [Notificaciones] Correo de sensor desconectado ({sensor_nombre}) enviado a: {', '.join(lista_destinos)}")
        return {"enviado": True, "destinatarios": lista_destinos, "asunto": asunto}
    except Exception as exc:
        print(f"⚠️ [SMTP Error] No se pudo enviar el correo de alerta de sensor a {lista_destinos}: {exc}")
        return {"enviado": False, "error": str(exc), "destinatarios": lista_destinos}


def _debe_notificar(clave_falla: str, forzar: bool = False) -> bool:
    """Verifica si ya transcurrió el tiempo de enfriamiento (cooldown) para esta falla."""
    ahora = time.monotonic()
    cooldown_seg = max(60, int(settings.ALERT_COOLDOWN_MINUTES) * 60)
    with _alert_lock:
        if not forzar:
            ultimo = _ultimas_notificaciones.get(clave_falla)
            if ultimo is not None and (ahora - ultimo) < cooldown_seg:
                return False
        _ultimas_notificaciones[clave_falla] = ahora
        return True


def limpiar_cooldown_sensor(clave_prefix: Optional[str] = None) -> None:
    """Limpia el cooldown de un sensor específico cuando vuelve a conectarse, o todos si es None."""
    with _alert_lock:
        if clave_prefix is None:
            _ultimas_notificaciones.clear()
        else:
            claves = [k for k in _ultimas_notificaciones if k == clave_prefix or k.startswith(f"{clave_prefix}_")]
            for k in claves:
                _ultimas_notificaciones.pop(k, None)


def _despachar_notificacion(
    clave_falla: str,
    sensor_nombre: str,
    motivo: str,
    detalle: str,
    valor_estimado: Optional[float] = None,
    ultima_lectura: Optional[str] = None,
) -> Dict[str, Any]:
    res_correo = enviar_correo_sensor_desconectado(
        sensor_nombre=sensor_nombre,
        motivo=motivo,
        detalle=detalle,
        valor_estimado=valor_estimado,
        ultima_lectura=ultima_lectura,
    )

    try:
        registrar_log(
            modulo="Monitoreo IoT",
            accion="SENSOR_DESCONECTADO",
            entidad="sensor",
            detalle={
                "clave_falla": clave_falla,
                "sensor": sensor_nombre,
                "motivo": motivo,
                "detalle": detalle,
                "valor_estimado": valor_estimado,
                "correo_enviado": res_correo.get("enviado", False),
                "destinatarios": res_correo.get("destinatarios", []),
            },
        )
    except Exception:
        pass

    registro = {
        "clave_falla": clave_falla,
        "sensor": sensor_nombre,
        "motivo": motivo,
        "detalle": detalle,
        "valor_estimado": valor_estimado,
        "ultima_lectura": ultima_lectura,
        "fecha_hora": datetime.now().isoformat(),
        "correo": res_correo,
    }
    with _alert_lock:
        _historial_notificaciones.append(registro)
        if len(_historial_notificaciones) > 50:
            del _historial_notificaciones[:-50]
    return registro


def notificar_sensor_desconectado(
    clave_falla: str,
    sensor_nombre: str,
    motivo: str,
    detalle: str,
    valor_estimado: Optional[float] = None,
    ultima_lectura: Optional[str] = None,
    forzar: bool = False,
    en_background: bool = True,
) -> Optional[Dict[str, Any]]:
    """Dispara el envío del correo al administrador si el sensor está desconectado y no está en cooldown."""
    if not _debe_notificar(clave_falla, forzar=forzar):
        return None

    if en_background:
        hilo = threading.Thread(
            target=_despachar_notificacion,
            args=(clave_falla, sensor_nombre, motivo, detalle, valor_estimado, ultima_lectura),
            daemon=True,
        )
        hilo.start()
        return {"en_cola": True, "clave_falla": clave_falla, "sensor": sensor_nombre}

    return _despachar_notificacion(
        clave_falla=clave_falla,
        sensor_nombre=sensor_nombre,
        motivo=motivo,
        detalle=detalle,
        valor_estimado=valor_estimado,
        ultima_lectura=ultima_lectura,
    )


def obtener_historial_notificaciones() -> List[Dict[str, Any]]:
    """Devuelve el historial reciente de notificaciones de desconexión enviadas."""
    with _alert_lock:
        return list(reversed(_historial_notificaciones))
