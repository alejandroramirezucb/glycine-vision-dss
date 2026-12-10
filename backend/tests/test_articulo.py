import numpy as np
import pytest

from inference.diagnosis import DiagnosisService
from inference.leaf_analyzer import SeverityAnalyzer
from inference.preprocessor import Preprocessor
from inference.quantization import dequantize
from inference.segmenter import LeafSegmenter

VERDE = (40, 140, 40)
NECROSIS = (120, 70, 30)


class SegmentadorFijo:
    def __init__(self, mascara):
        self.mascara = mascara

    def segment(self, _imagen):
        return self.mascara


class ClasificadorFijo:
    def __init__(self, p_enferma=0.0, etiqueta="roya", confianza=0.9):
        self.p_enferma = p_enferma
        self.etiqueta = etiqueta
        self.confianza = confianza
        self.llamadas = 0

    def predict(self, _original, _aislada):
        self.llamadas += 1
        return np.array([self.p_enferma], dtype=np.float32)

    def probability_diseased(self, _puntajes):
        return self.p_enferma

    def top(self, _puntajes, _minimo):
        return self.etiqueta, self.confianza


def servicio(p_enferma, mascara):
    salud = ClasificadorFijo(p_enferma=p_enferma)
    afeccion = ClasificadorFijo()
    diagnostico = DiagnosisService(
        segmenter=SegmentadorFijo(mascara),
        health=salud,
        disease=afeccion,
        severity=SeverityAnalyzer(),
        preprocessor=Preprocessor(),
        climate_provider=lambda _lat, _lon: None,
        health_gate=0.5,
        disease_confidence=0.5,
        max_image_side=256,
    )
    return diagnostico, afeccion


def hoja(color_sintoma=None, fraccion=0.0):
    imagen = np.zeros((256, 256, 3), dtype=np.uint8)
    imagen[:] = VERDE
    if color_sintoma is not None:
        filas = int(256 * fraccion)
        imagen[:filas] = color_sintoma
    return imagen


@pytest.mark.parametrize(
    ("porcentaje", "nivel"),
    [
        (0.0, "minima"),
        (4.9, "minima"),
        (5.0, "leve"),
        (14.9, "leve"),
        (15.0, "moderada"),
        (34.9, "moderada"),
        (35.0, "severa"),
        (59.9, "severa"),
        (60.0, "critica"),
        (100.0, "critica"),
    ],
)
def test_intervalos_de_severidad(porcentaje, nivel):
    assert SeverityAnalyzer.level(porcentaje) == nivel


def test_severidad_es_el_porcentaje_de_area_foliar_afectada():
    mascara = np.ones((256, 256), dtype=np.uint8)
    _, sana, _ = SeverityAnalyzer().analyze(hoja(), mascara)
    _, afectada, componentes = SeverityAnalyzer().analyze(hoja(NECROSIS, 0.25), mascara)
    assert sana == 0.0
    assert afectada == 25.0
    assert componentes["necrosis_pct"] == 25.0


def test_severidad_solo_cuenta_la_region_foliar():
    mascara = np.zeros((256, 256), dtype=np.uint8)
    mascara[128:] = 1
    _, severidad, _ = SeverityAnalyzer().analyze(hoja(NECROSIS, 0.25), mascara)
    assert severidad == 0.0


def test_shades_of_gray_usa_minkowski_6_y_ganancias_acotadas():
    preprocesador = Preprocessor()
    assert preprocesador._p == 6
    gris = np.full((32, 32, 3), 100, dtype=np.uint8)
    np.testing.assert_array_equal(preprocesador.normalize(gris), gris)
    sesgada = np.zeros((32, 32, 3), dtype=np.uint8)
    sesgada[:] = (200, 20, 20)
    normalizada = preprocesador.normalize(sesgada).astype(np.float32)
    ganancias = normalizada[0, 0] / sesgada[0, 0]
    assert ganancias.min() == pytest.approx(0.6, abs=0.01)
    assert ganancias.max() == pytest.approx(1.6, abs=0.06)


def test_hoja_aislada_pone_el_fondo_en_cero():
    imagen = np.full((4, 4, 3), 200, dtype=np.uint8)
    mascara = np.zeros((4, 4), dtype=np.uint8)
    mascara[:2] = 1
    aislada = Preprocessor().isolate(imagen, mascara)
    assert aislada[:2].min() == 200
    assert aislada[2:].max() == 0


def test_descuantizacion_usa_scale_y_zero_point_del_tensor():
    crudo = np.array([0, 128, 255], dtype=np.uint8)
    detalle = {"dtype": np.uint8, "quantization": (1 / 256, 0)}
    np.testing.assert_allclose(dequantize(crudo, detalle), [0.0, 0.5, 255 / 256])
    detalle_con_cero = {"dtype": np.int8, "quantization": (0.5, -128)}
    np.testing.assert_allclose(dequantize(np.array([-128, 0], dtype=np.int8), detalle_con_cero), [0.0, 64.0])


def test_segmentador_conserva_la_mayor_componente_y_las_de_al_menos_15_por_ciento():
    mascara = np.zeros((100, 100), dtype=np.uint8)
    mascara[0:40, 0:40] = 1
    mascara[60:80, 60:80] = 1
    mascara[90:95, 0:5] = 1
    resultado = LeafSegmenter._largest_component(mascara)
    assert resultado[20, 20] == 1
    assert resultado[70, 70] == 1
    assert resultado[92, 2] == 0


def test_hoja_sana_termina_sin_ejecutar_m2_ni_severidad():
    mascara = np.ones((256, 256), dtype=np.uint8)
    diagnostico, afeccion = servicio(0.1, mascara)
    resultado = diagnostico.diagnose(hoja(NECROSIS, 0.5), None, None)
    assert afeccion.llamadas == 0
    assert resultado["enfermedades_detectadas"] == []
    assert resultado["global_severity_pct"] == 0.0


def test_hoja_enferma_ejecuta_m2_y_estima_severidad():
    mascara = np.ones((256, 256), dtype=np.uint8)
    imagen = hoja(NECROSIS, 0.25)
    preprocesador = Preprocessor()
    _, esperada, _ = SeverityAnalyzer().analyze(preprocesador.normalize(imagen), mascara)
    diagnostico, afeccion = servicio(0.9, mascara)
    resultado = diagnostico.diagnose(np.ascontiguousarray(imagen[:, :, ::-1]), None, None)
    hallazgo = resultado["enfermedades_detectadas"][0]
    assert afeccion.llamadas == 1
    assert hallazgo["clase"] == "roya"
    assert esperada > 0
    assert hallazgo["coverage_pct"] == resultado["global_severity_pct"] == esperada
    assert hallazgo["nivel"] == SeverityAnalyzer.level(esperada)
