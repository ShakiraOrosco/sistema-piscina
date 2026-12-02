"""Pruebas unitarias para el módulo de dosificación de químicos y control de actuadores."""

import pytest
from backend.app.services.dosificacion_service import (
    dosificacion_manager,
    FACTOR_CLORO_L_POR_G,
    FACTOR_OTROS_L_POR_G,
    PULSOS_POR_LITRO,
)


def test_calculo_volumen_cloro():
    """Para cloro: cada 100g son 10 litros (0.10 L/g)."""
    # 100g de cloro deben ser 10.0L
    c1 = dosificacion_manager.calcular_volumen("Cloro", 100.0)
    assert c1["litros_objetivo"] == 10.0
    assert c1["es_cloro"] is True
    assert c1["pulsos_estimados"] == int(10.0 * PULSOS_POR_LITRO)

    # 25g de cloro deben ser 2.5L
    c2 = dosificacion_manager.calcular_volumen("Cloro", 25.0)
    assert c2["litros_objetivo"] == 2.5

    # 50g de cloro deben ser 5.0L
    c3 = dosificacion_manager.calcular_volumen("cloro liquido", 50.0)
    assert c3["litros_objetivo"] == 5.0


def test_calculo_volumen_otros_quimicos():
    """Para otros químicos (ej. Sulfato de Aluminio, Sulfato de Cobre): cada 1000g son 50 litros."""
    # 1000g de sulfato de aluminio deben ser 50.0L
    c1 = dosificacion_manager.calcular_volumen("Sulfato de Aluminio", 1000.0)
    assert c1["litros_objetivo"] == 50.0
    assert c1["es_cloro"] is False
    assert c1["pulsos_estimados"] == int(50.0 * PULSOS_POR_LITRO)

    # 500g de sulfato de aluminio deben ser 25.0L
    c2 = dosificacion_manager.calcular_volumen("Sulfato de Aluminio", 500.0)
    assert c2["litros_objetivo"] == 25.0

    # 5g de sulfato de cobre deben ser 0.25L
    c3 = dosificacion_manager.calcular_volumen("Sulfato de Cobre", 5.0)
    assert c3["litros_objetivo"] == 0.25


def test_iniciar_y_detener_dosificacion():
    """Verifica que se inicie y se detenga correctamente el proceso de dosificación."""
    res_inicio = dosificacion_manager.iniciar(
        quimico="Cloro",
        cantidad_g=50.0,
        tipo="parcial",
        descontar_inventario=False,
        validar_cuota_maxima=False
    )
    assert res_inicio["ok"] is True
    assert res_inicio["calculo"]["litros_objetivo"] == 5.0

    estado = dosificacion_manager.obtener_estado()
    assert estado["activa"] is True
    assert estado["bomba_encendida"] is True
    assert estado["valvula_abierta"] is True
    assert estado["litros_objetivo"] == 5.0

    # Detener de emergencia
    res_stop = dosificacion_manager.detener("Prueba unitaria de parada")
    assert res_stop["ok"] is True

    estado_fin = dosificacion_manager.obtener_estado()
    assert estado_fin["activa"] is False
    assert estado_fin["bomba_encendida"] is False
    assert estado_fin["valvula_abierta"] is False


def test_api_endpoints_dosificacion():
    """Prueba las llamadas HTTP a los endpoints de dosificación."""
    from fastapi.testclient import TestClient
    from backend.app.main import app

    client = TestClient(app)

    # 1. Endpoint calcular
    res = client.get("/api/dosificacion/calcular?quimico=Cloro&cantidad_g=100")
    assert res.status_code == 200
    data = res.json()
    assert data["litros_objetivo"] == 10.0
    assert data["es_cloro"] is True

    res2 = client.get("/api/dosificacion/calcular?quimico=Sulfato+de+Aluminio&cantidad_g=1000")
    assert res2.status_code == 200
    assert res2.json()["litros_objetivo"] == 50.0

    # 2. Endpoint estado
    res_est = client.get("/api/dosificacion/estado")
    assert res_est.status_code == 200
    assert "activa" in res_est.json()

    # 3. Endpoint detener
    res_det = client.post("/api/dosificacion/detener", json={"motivo": "Test API"})
    assert res_det.status_code == 200
    assert res_det.json()["ok"] is True


def test_aluminio_solo_en_dosificacion_final():
    """El Sulfato de Aluminio solo debe permitirse en tipo='final', no en tipo='parcial'."""
    # Intentar como parcial debe fallar
    res_parcial = dosificacion_manager.iniciar(
        quimico="Sulfato de Aluminio",
        cantidad_g=100.0,
        tipo="parcial",
        descontar_inventario=False,
        validar_cuota_maxima=False
    )
    assert res_parcial["ok"] is False
    assert "solo se puede aplicar en la Dosificación Final" in res_parcial["error"]

    # Intentar como final debe tener éxito
    res_final = dosificacion_manager.iniciar(
        quimico="Sulfato de Aluminio",
        cantidad_g=100.0,
        tipo="final",
        descontar_inventario=False,
        validar_cuota_maxima=False
    )
    assert res_final["ok"] is True
    assert res_final["calculo"]["litros_objetivo"] == 5.0

    # Limpiar estado
    dosificacion_manager.detener("Fin prueba aluminio")


def test_notificacion_correo_sensor_desconectado(monkeypatch):
    """Verifica que al detectar un sensor desconectado (sin_dato / sin_conexion) se envíe un correo al administrador."""
    from backend.app.routers.monitoring import _construir_alertas_desde_datos
    from backend.app.services import notificacion_service

    notificacion_service.limpiar_cooldown_sensor()
    correos_enviados = []

    def mock_enviar_correo(**kwargs):
        correos_enviados.append(kwargs)
        return {"enviado": True, "destinatarios": ["shakiraog2005@gmail.com"]}

    monkeypatch.setattr(notificacion_service, "enviar_correo_sensor_desconectado", mock_enviar_correo)

    # 1. Simular detección de sensor de pH sin conexión en _construir_alertas_desde_datos
    info_simulada = {
        "estado_sensores": {
            "minutos_sin_lecturas": 95,
            "ph": {"estado": "sin_conexion", "ultima_valida": "2026-11-27T17:00:00"},
            "turbidez": {"estado": "ok", "ultima_valida": "2026-11-27T17:00:00"},
            "temperatura": {"estado": "ok", "ultima_valida": "2026-11-27T17:00:00"},
        },
        "valores_estimados": {
            "ph": {"valor": 7.36},
        },
    }
    mediciones_simuladas = [
        {"fecha_hora": "2026-11-27T17:00:00", "ph": None, "turbidez": 2.95, "temperatura": 29.3}
    ]

    alertas = _construir_alertas_desde_datos(
        mediciones=mediciones_simuladas,
        info=info_simulada,
        pred_dict=None,
        aforo_actual=10,
        aplicadas={},
        ultimas_horas={},
    )
    assert any("Sensor de pH sin conexión" in a["msg"] for a in alertas)

    # Esperar breve instante al hilo background
    import time
    for _ in range(20):
        if correos_enviados:
            break
        time.sleep(0.05)

    assert len(correos_enviados) == 1
    assert "Sensor de pH" in correos_enviados[0]["sensor_nombre"]
    assert "sin conexión" in correos_enviados[0]["motivo"]
    assert correos_enviados[0]["valor_estimado"] == 7.36

    # 2. Una segunda llamada inmediata no debe reenviar el correo (cooldown activo)
    _construir_alertas_desde_datos(
        mediciones=mediciones_simuladas,
        info=info_simulada,
        pred_dict=None,
        aforo_actual=10,
        aplicadas={},
        ultimas_horas={},
    )
    time.sleep(0.1)
    assert len(correos_enviados) == 1

