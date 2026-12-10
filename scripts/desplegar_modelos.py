import argparse
import shutil
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent

DESTINOS = [
    ("model1_int8.tflite", "app/assets/models/hs/model.tflite"),
    ("labels_m1.txt", "app/assets/models/hs/labels.txt"),
    ("model2.tflite", "app/assets/models/pd/model_unquant.tflite"),
    ("labels_m2.txt", "app/assets/models/pd/labels.txt"),
    ("model_seg_int8.tflite", "app/assets/models/seg/model_seg.tflite"),
    ("model1.tflite", "models/health/model.tflite"),
    ("model1_int8.tflite", "models/health/model_int8.tflite"),
    ("labels_m1.txt", "models/health/labels.txt"),
    ("model2.tflite", "models/disease/model.tflite"),
    ("model2_int8.tflite", "models/disease/model_int8.tflite"),
    ("labels_m2.txt", "models/disease/labels.txt"),
    ("model_seg.tflite", "models/segmentation/model.tflite"),
    ("model_seg_int8.tflite", "models/segmentation/model_int8.tflite"),
]


def desplegar(origen: Path) -> None:
    if not origen.is_dir():
        sys.exit(f"No existe la carpeta de origen: {origen}. Ejecuta antes el notebook 06.")
    faltantes = sorted({desde for desde, _ in DESTINOS if not (origen / desde).is_file()})
    if faltantes:
        sys.exit(f"Faltan artefactos en {origen}:\n  " + "\n  ".join(faltantes))
    for desde, hasta in DESTINOS:
        destino = RAIZ / hasta
        destino.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(origen / desde, destino)
        print(f"{hasta:<44} {destino.stat().st_size / 2**20:8.2f} MB")
    print("\nDespliegue completo.")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Coloca los modelos exportados por el notebook 06 donde los esperan la app y el backend."
    )
    parser.add_argument("--origen", type=Path, default=RAIZ / "training/outputs")
    desplegar(parser.parse_args().origen.resolve())


if __name__ == "__main__":
    main()
