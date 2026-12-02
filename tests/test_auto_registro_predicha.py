from datetime import datetime

from backend.app.services import auto_registro_service as ars
from backend.lstm.src.prediction.prediccion_service import seleccionar_franjas
from backend.lstm.src.prediction.pronostico_sensores import detectar_fallas, pronosticar_dia


class _FakeCursor:
    def __init__(self, conn, dict_mode=False):
        self.conn = conn
        self.dict_mode = dict_mode
        self._rows = []

    def execute(self, sql, params=None):
        q = " ".join(sql.split()).lower()
        params = params or ()
        if q.startswith("alter table medicion"):
            self._rows = []
        elif q.startswith("delete from medicion where id_medicion = any"):
            ids = set(params[0])
            self.conn.mediciones = [m for m in self.conn.mediciones if m["id_medicion"] not in ids]
            self._rows = []
        elif "from jornada where fecha" in q:
            self._rows = [(99,)]
        elif "from medicion" in q and "origen = 'predicha'" in q:
            predichas = [m for m in self.conn.mediciones if m.get("origen") == "predicha"]
            self._rows = (
                [{"id_medicion": m["id_medicion"], "fecha_hora": m["fecha_hora"]} for m in predichas]
                if self.dict_mode
                else [(m["id_medicion"], m["fecha_hora"]) for m in predichas]
            )
        elif "from medicion" in q:
            self._rows = (
                [dict(m) for m in sorted(self.conn.mediciones, key=lambda x: x["fecha_hora"])]
                if self.dict_mode
                else [
                    (m["id_medicion"], m["fecha_hora"], m["ph"], m["turbidez"], m["temperatura"], m["origen"])
                    for m in sorted(self.conn.mediciones, key=lambda x: x["fecha_hora"])
                ]
            )
        elif q.startswith("insert into medicion"):
            id_jornada, fh, ph, turb, temp = params
            origen = "predicha" if "'predicha'" in q else "sensor"
            self.conn.next_id += 1
            self.conn.mediciones.append(
                {
                    "id_medicion": self.conn.next_id,
                    "id_jornada": id_jornada,
                    "fecha_hora": fh,
                    "ph": ph,
                    "turbidez": turb,
                    "temperatura": temp,
                    "origen": origen,
                }
            )
            self._rows = [(self.conn.next_id,)]
        else:
            self._rows = []

    def fetchall(self):
        return list(self._rows)

    def fetchone(self):
        return self._rows[0] if self._rows else None

    def close(self):
        pass


class _FakeConn:
    def __init__(self, mediciones=None):
        self.mediciones = list(mediciones or [])
        self.next_id = max((m["id_medicion"] for m in self.mediciones), default=0)
        self.commits = 0

    def cursor(self, cursor_factory=None):
        return _FakeCursor(self, dict_mode=cursor_factory is not None)

    def commit(self):
        self.commits += 1

    def rollback(self):
        pass

    def close(self):
        pass


def test_registra_horas_faltantes_despues_del_margen_de_gracia(monkeypatch):
    conn = _FakeConn(
        [
            {
                "id_medicion": 1,
                "id_jornada": 99,
                "fecha_hora": datetime(2026, 12, 1, 8, 2, 0),
                "ph": 7.22,
                "turbidez": 1.20,
                "temperatura": 26.5,
                "origen": "sensor",
            },
            {
                "id_medicion": 2,
                "id_jornada": 99,
                "fecha_hora": datetime(2026, 12, 1, 9, 57, 0),  # adelanto de 3 min -> cubre 10:00
                "ph": 7.30,
                "turbidez": 1.80,
                "temperatura": 28.0,
                "origen": "sensor",
            },
        ]
    )

    perfiles = {
        "ph": {8: 7.2, 9: 7.25, 10: 7.3, 11: 7.35, 12: 7.4},
        "turbidez": {8: 1.2, 9: 1.5, 10: 1.9, 11: 2.4, 12: 3.0},
        "temperatura": {8: 26.5, 9: 27.2, 10: 28.1, 11: 29.2, 12: 30.3},
        "banistas": {},
    }
    monkeypatch.setattr(ars, "obtener_perfil_historico", lambda _c: perfiles)
    monkeypatch.setattr(ars, "get_dict_cursor", lambda c: c.cursor(cursor_factory=True))
    monkeypatch.setattr(ars, "_columna_origen_verificada", True)

    # A las 11:06 con gracia de 5 min:
    # - 08:00 ya cubierta (08:02)
    # - 09:00 ya cubierta (09:57 tiene hour==9)
    # - 10:00 ya cubierta (09:57 está a 3 min antes de 10:00)
    # - 11:00 FALTA y ya pasó 11:05 -> debe registrarse como 'predicha'
    res = ars.verificar_y_registrar_horas_faltantes(
        ahora=datetime(2026, 12, 1, 11, 6, 0),
        conn=conn,
        notificar=False,
        recalcular=False,
        hora_inicio=8,
        hora_fin=20,
        gracia_minutos=5,
    )

    assert res["total_registradas"] == 1
    assert res["registradas"][0]["hora"] == "11:00"
    assert res["registradas"][0]["origen"] == "predicha"
    assert 6.0 <= res["registradas"][0]["ph"] <= 9.0
    assert res["registradas"][0]["turbidez"] >= 0.0
    assert 15.0 <= res["registradas"][0]["temperatura"] <= 40.0

    # Una segunda llamada en la misma hora no debe duplicar registros
    res2 = ars.verificar_y_registrar_horas_faltantes(
        ahora=datetime(2026, 12, 1, 11, 10, 0),
        conn=conn,
        notificar=False,
        recalcular=False,
        hora_inicio=8,
        hora_fin=20,
        gracia_minutos=5,
    )
    assert res2["total_registradas"] == 0


def test_no_registra_antes_del_margen_de_gracia(monkeypatch):
    conn = _FakeConn(
        [
            {
                "id_medicion": 1,
                "id_jornada": 99,
                "fecha_hora": datetime(2026, 12, 1, 8, 0, 0),
                "ph": 7.22,
                "turbidez": 1.20,
                "temperatura": 26.5,
                "origen": "sensor",
            }
        ]
    )
    monkeypatch.setattr(ars, "obtener_perfil_historico", lambda _c: {})
    monkeypatch.setattr(ars, "get_dict_cursor", lambda c: c.cursor(cursor_factory=True))
    monkeypatch.setattr(ars, "_columna_origen_verificada", True)

    # A las 09:03 con gracia de 5 min todavía esperamos a los sensores para las 09:00
    res = ars.verificar_y_registrar_horas_faltantes(
        ahora=datetime(2026, 12, 1, 9, 3, 0),
        conn=conn,
        notificar=False,
        recalcular=False,
        hora_inicio=8,
        hora_fin=20,
        gracia_minutos=5,
    )
    assert res["total_registradas"] == 0


def test_lectura_real_tardia_reemplaza_predicha_de_la_misma_hora(monkeypatch):
    conn = _FakeConn(
        [
            {
                "id_medicion": 10,
                "id_jornada": 99,
                "fecha_hora": datetime(2026, 12, 1, 10, 0, 0),
                "ph": 7.31,
                "turbidez": 2.10,
                "temperatura": 28.2,
                "origen": "predicha",
            },
            {
                "id_medicion": 11,
                "id_jornada": 99,
                "fecha_hora": datetime(2026, 12, 1, 11, 0, 0),
                "ph": 7.35,
                "turbidez": 2.50,
                "temperatura": 29.0,
                "origen": "predicha",
            },
        ]
    )
    monkeypatch.setattr(ars, "get_dict_cursor", lambda c: c.cursor(cursor_factory=True))
    monkeypatch.setattr(ars, "_columna_origen_verificada", True)

    borradas = ars.reemplazar_predicha_si_existe(conn, 99, datetime(2026, 12, 1, 10, 14, 0))
    assert borradas == 1
    assert [m["id_medicion"] for m in conn.mediciones] == [11]


def test_detectar_fallas_y_pronostico_respetan_origen_predicha():
    mediciones = [
        {
            "fecha_hora": datetime(2026, 12, 1, 8, 0, 0),
            "ph": 7.22,
            "turbidez": 1.15,
            "temperatura": 26.4,
            "origen": "sensor",
        },
        {
            "fecha_hora": datetime(2026, 12, 1, 10, 0, 0),
            "ph": 7.30,
            "turbidez": 1.90,
            "temperatura": 28.0,
            "origen": "predicha",
        },
    ]
    # A las 10:30 han pasado 150 min desde la última lectura REAL (08:00) -> sigue sin_conexion
    estado = detectar_fallas(mediciones, ahora=datetime(2026, 12, 1, 10, 30, 0), umbral_min=90)
    assert estado["ph"]["estado"] == "sin_conexion"
    assert estado["turbidez"]["estado"] == "sin_conexion"
    assert estado["temperatura"]["estado"] == "sin_conexion"

    # El pronóstico arranca desde las 11:00 (después de la lectura predicha ya registrada a las 10:00)
    pron = pronosticar_dia(mediciones, ahora=datetime(2026, 12, 1, 10, 30, 0))
    assert pron["ph"][0]["fecha_hora"].endswith("T11:00:00")

    # En seleccionar_franjas, una lectura `predicha` en 12:00 se marca como 'estimada', no 'real'
    mediciones_franja = [
        {"fecha_hora": datetime(2026, 12, 1, 8, 0), "ph": 7.2, "turbidez": 1.2, "temperatura": 26.5, "origen": "sensor"},
        {"fecha_hora": datetime(2026, 12, 1, 12, 0), "ph": 7.4, "turbidez": 3.0, "temperatura": 30.5, "origen": "predicha"},
    ]
    franjas = seleccionar_franjas(mediciones_franja)
    assert franjas[0]["origen_general"] == "real"
    assert franjas[1]["capturada"] is True
    assert franjas[1]["origen_general"] == "estimada"
