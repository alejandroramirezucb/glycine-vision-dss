"""Calcula el costo computacional de la Tabla 3 del articulo.

Para cada modelo cuenta los parametros del .keras, mide los MACs de una
inferencia con el perfilador de TensorFlow (FLOPs / 2, lote de 1) y toma el
tamano de los .tflite float32 e int8 en megabytes decimales (10**6 bytes).
Escribe training/outputs/costo_computacional.csv.
"""

import csv
import os
import sys
from pathlib import Path

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")

import tensorflow as tf
from tensorflow.python.framework.convert_to_constants import (
    convert_variables_to_constants_v2,
)

RAIZ = Path(__file__).resolve().parent.parent
SALIDAS = RAIZ / "training/outputs"
MODELOS = {
    "M_seg (U-Net ResNet50)": ("model_seg.keras", "model_seg.tflite", "model_seg_int8.tflite"),
    "M1 (EfficientNetB1)": ("model1_binary.keras", "model1.tflite", "model1_int8.tflite"),
    "M2 (EfficientNetB0)": ("model2_pathogen.keras", "model2.tflite", "model2_int8.tflite"),
}
COLUMNAS = ["Modelo", "Parametros (M)", "MACs (G)", "Tamano float32 (MB)", "Tamano int8 (MB)"]


def macs(modelo):
    firmas = [tf.TensorSpec([1, *entrada.shape[1:]], tf.float32) for entrada in modelo.inputs]
    funcion = tf.function(lambda *x: modelo(list(x) if len(x) > 1 else x[0], training=False))
    grafo = convert_variables_to_constants_v2(funcion.get_concrete_function(*firmas)).graph
    opciones = tf.compat.v1.profiler.ProfileOptionBuilder.float_operation()
    opciones["output"] = "none"
    perfil = tf.compat.v1.profiler.profile(graph=grafo, run_meta=tf.compat.v1.RunMetadata(), cmd="op", options=opciones)
    return perfil.total_float_ops / 2


def megabytes(nombre):
    return (SALIDAS / nombre).stat().st_size / 1e6


def main():
    faltantes = [n for archivos in MODELOS.values() for n in archivos if not (SALIDAS / n).exists()]
    if faltantes:
        print("Faltan en training/outputs: " + ", ".join(faltantes))
        return 1
    filas = []
    for nombre, (keras, flotante, entero) in MODELOS.items():
        modelo = tf.keras.models.load_model(SALIDAS / keras, compile=False, safe_mode=False)
        filas.append(
            {
                "Modelo": nombre,
                "Parametros (M)": round(modelo.count_params() / 1e6, 2),
                "MACs (G)": round(macs(modelo) / 1e9, 2),
                "Tamano float32 (MB)": round(megabytes(flotante), 2),
                "Tamano int8 (MB)": round(megabytes(entero), 2),
            }
        )
        tf.keras.backend.clear_session()
    destino = SALIDAS / "costo_computacional.csv"
    with destino.open("w", newline="", encoding="utf-8") as archivo:
        escritor = csv.DictWriter(archivo, fieldnames=COLUMNAS)
        escritor.writeheader()
        escritor.writerows(filas)
    for fila in filas:
        print(", ".join(f"{clave}: {valor}" for clave, valor in fila.items()))
    print(f"\nEscrito {destino.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
