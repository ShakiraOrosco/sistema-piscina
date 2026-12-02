import sys
import os
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

if sys.platform == "win32":
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

# Agregar la carpeta backend al sys.path si no está
backend_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if backend_dir not in sys.path:
    sys.path.insert(0, backend_dir)

# Agregar la raíz del proyecto (sistema-piscina/) para poder importar el paquete `lstm`
project_root = os.path.dirname(backend_dir)
if project_root not in sys.path:
    sys.path.insert(0, project_root)


from .routers.auth import router as auth_router
from .routers.monitoring import router
from .routers.caja import router as caja_router
from .routers.inventario import router as inventario_router
from .routers.auditoria import router as auditoria_router
from .routers.reportes import router as reportes_router
from .routers.dosificacion import router as dosificacion_router
from .services.auto_registro_service import (
    detener_auto_registro_background,
    iniciar_auto_registro_background,
)

try:
    from detector_camara import start_camera_service_background, stop_camera_service_background
except Exception:
    try:
        from backend.detector_camara import start_camera_service_background, stop_camera_service_background
    except Exception as e:
        def start_camera_service_background():
            print(f"[Aviso] Servicio de cámara no disponible: {e}")
        def stop_camera_service_background():
            pass



@asynccontextmanager
async def lifespan(app: FastAPI):
    # Iniciar detección de cámara solo si está habilitada (por defecto desactivada para no bloquear arranque si no hay hardware)
    iniciar_camara = os.getenv("AUTO_START_CAMERA", "false").lower() in ("true", "1", "yes")
    if iniciar_camara:
        try:
            start_camera_service_background()
        except Exception as e:
            print(f"[Aviso] No se pudo iniciar el servicio de cámara: {e}")
    try:
        iniciar_auto_registro_background()
    except Exception as e:
        print(f"[Aviso] No se pudo iniciar el auto-registro horario: {e}")
    yield
    try:
        detener_auto_registro_background()
    except Exception:
        pass
    if iniciar_camara:
        try:
            stop_camera_service_background()
        except Exception:
            pass


app = FastAPI(
    title="Sistema de Monitoreo y Dosificación de Piscina",
    version="1.0.0",
    lifespan=lifespan,
)

# Configuración flexible de CORS para permitir acceso desde cualquier dispositivo (red local, docker, etc.)
cors_origins_env = os.getenv("CORS_ORIGINS", "*").strip()
if cors_origins_env == "*" or not cors_origins_env:
    app.add_middleware(
        CORSMiddleware,
        allow_origin_regex=r"^https?://.*",
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
else:
    origins = [orig.strip() for orig in cors_origins_env.split(",") if orig.strip()]
    app.add_middleware(
        CORSMiddleware,
        allow_origins=origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

app.include_router(router)
app.include_router(auth_router)
app.include_router(caja_router)
app.include_router(inventario_router)
app.include_router(auditoria_router)
app.include_router(reportes_router)
app.include_router(dosificacion_router)
