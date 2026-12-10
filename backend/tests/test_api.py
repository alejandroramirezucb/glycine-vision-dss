import subprocess
import sys

import cv2
import numpy as np
import pytest
from fastapi.testclient import TestClient
from test_articulo import NECROSIS, hoja, servicio

from api import create_app

RESPUESTA = {"enfermedades_detectadas": [], "global_severity_pct": 0.0, "seg_mask": None, "climate": None}


class ServicioFijo:
    def __init__(self):
        self.coordenadas = None

    def diagnose(self, image_bgr, lat, lon):
        self.coordenadas = (lat, lon)
        return RESPUESTA


def png(ancho: int, alto: int) -> bytes:
    return cv2.imencode(".png", np.zeros((alto, ancho), dtype=np.uint8))[1].tobytes()


def enviar(cliente: TestClient, contenido: bytes, **campos):
    return cliente.post("/api/diagnose", files={"image": ("hoja.png", contenido, "image/png")}, data=campos)


@pytest.fixture
def servicio_fijo():
    return ServicioFijo()


@pytest.fixture
def cliente(servicio_fijo):
    return TestClient(create_app(servicio_fijo))


def test_diagnostica_y_envia_coordenadas_con_dos_decimales(cliente, servicio_fijo):
    respuesta = enviar(cliente, png(32, 32), lat="-17.78345", lon="-63.18219")
    assert respuesta.status_code == 200
    assert respuesta.json() == RESPUESTA
    assert servicio_fijo.coordenadas == (-17.78, -63.18)


def test_rechaza_archivos_mayores_al_limite(servicio_fijo):
    cliente = TestClient(create_app(servicio_fijo, max_upload_bytes=100))
    assert enviar(cliente, png(64, 64) + bytes(200)).status_code == 413


def test_rechaza_contenido_que_no_es_imagen(cliente):
    assert enviar(cliente, b"no es una imagen").status_code == 415


def test_rechaza_imagenes_con_demasiados_pixeles():
    script = (
        "import api, cv2, numpy as np\n"
        "from fastapi.testclient import TestClient\n"
        "png = cv2.imencode('.png', np.zeros((8000, 8000), dtype=np.uint8))[1].tobytes()\n"
        "cliente = TestClient(api.create_app(None))\n"
        "print(cliente.post('/api/diagnose', files={'image': ('h.png', png, 'image/png')}).status_code)\n"
    )
    salida = subprocess.run([sys.executable, "-c", script], capture_output=True, text=True, check=True)
    assert salida.stdout.strip() == "415"


@pytest.mark.parametrize("campos", [{"lat": "95"}, {"lat": "-91"}, {"lon": "181"}, {"lon": "-181"}])
def test_rechaza_coordenadas_fuera_de_rango(cliente, campos):
    assert enviar(cliente, png(32, 32), **campos).status_code == 422


def test_agrega_cabeceras_de_seguridad(cliente):
    cabeceras = enviar(cliente, png(32, 32)).headers
    assert cabeceras["x-content-type-options"] == "nosniff"
    assert cabeceras["cache-control"] == "no-store"
    assert cabeceras["x-frame-options"] == "DENY"
    assert cabeceras["referrer-policy"] == "no-referrer"


def test_la_respuesta_solo_incluye_los_campos_documentados():
    diagnostico, _ = servicio(0.9, np.ones((256, 256), dtype=np.uint8))
    resultado = diagnostico.diagnose(np.ascontiguousarray(hoja(NECROSIS, 0.25)[:, :, ::-1]), None, None)
    assert set(resultado) == {"enfermedades_detectadas", "global_severity_pct", "seg_mask", "climate"}
    assert set(resultado["enfermedades_detectadas"][0]) == {
        "clase",
        "coverage_pct",
        "avg_severidad_pct",
        "nivel",
        "avg_probability",
        "clorosis_pct",
        "necrosis_pct",
        "perforacion_pct",
    }
