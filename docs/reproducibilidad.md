# Reproducibilidad

Procedimiento completo para reconstruir el sistema desde cero: datos, entrenamiento, exportación y despliegue. Para saber de dónde sale cada cifra publicada, véase [`trazabilidad.md`](trazabilidad.md).

## Requisitos

| Entorno | Uso | Requisitos |
|---|---|---|
| Google Colab | Entrenamiento y evaluación | GPU T4 y versión de entorno de ejecución 2026.07, unos 4 días de cómputo acumulado para el ciclo completo con ablación |
| Local | App, backend y despliegue | Python 3.12, Flutter 3.x, Git LFS |

Las dependencias de los notebooks están en `training/requirements.txt` y las del backend en `backend/requirements.txt`. Ambos archivos fijan todas las versiones, incluidas las transitivas: son el lock que genera uv a partir de las dependencias directas declaradas en el `requirements.in` de la misma carpeta. El del backend se resuelve para cualquier sistema con Python 3.12. Tras cambiar un `requirements.in`, el lock se regenera con el comando que figura en su cabecera.

Los modelos publicados se entrenaron en Google Colab con GPU T4 y la versión de entorno de ejecución 2026.07: Ubuntu 22.04.5, Python 3.12.13, CUDA 12.8 y cuDNN 9.8, según el [registro público de Colab](https://github.com/googlecolab/backend-info/tree/eca0ea72bf83aa72f5f9710a214cc6f9c544e675). Los notebooks instalan los paquetes sin forzar actualizaciones, así que se usaron las versiones que ese entorno trae preinstaladas, entre ellas TensorFlow 2.20.0 y Keras 3.13.2. Son las mismas que registran los artefactos: Keras en el `metadata.json` de cada `.keras` y el conversor de TensorFlow Lite en los metadatos `CONVERSION_METADATA` de cada `.tflite`.

Por eso el lock de entrenamiento se genera tomando como restricción el `pip freeze` de ese entorno, y coincide con él en todos los paquetes salvo `imagehash`, que Colab no trae y se fija en 4.3.2. La primera celda de cada notebook instala este lock desde el tag `v1.0.0`. Colab mantiene disponible cada versión de entorno durante un año desde su publicación; pasado ese plazo, el lock sigue fijando los mismos paquetes sobre la versión más reciente.

## Datos

El conjunto curado se publica en [Hugging Face](https://huggingface.co/datasets/alejandroramirezucb/soybean_image_dataset). El notebook `01` lo descarga, pero puede obtenerse directamente:

```python
from huggingface_hub import snapshot_download

snapshot_download(repo_id="alejandroramirezucb/soybean_image_dataset",
                  repo_type="dataset", local_dir="./data")
```

El notebook `01` aplica los filtros de calidad, la deduplicación por MD5 y hash perceptual, y las particiones, y deja el resultado en `splits/`. Procesa el conjunto de entrenamiento antes que el de prueba para que la deduplicación no elimine imágenes de prueba en favor de duplicados de entrenamiento.

Para la validación frente al experto se requiere además `splits/severity_val/`, con las imágenes evaluadas agrupadas por clase real y un `labels.csv` que contenga `file_name`, `severidad_experto` y `patogeno_experto`. Las columnas de la aplicación **no** se registran ahí: el notebook `07` las calcula ejecutando la cascada.

## Orden de ejecución

El orden de ejecución está determinado por las dependencias siguientes:

```
01 ──> 02 ──┬──> 03 ──┬──> 05 ──> 06 ──> 13
            │         │
            ├──> 04 ──┘
            │
            └──> 07
                 08 ──> 09 ──> 10 ──> 11
                 12
```

**El segmentador (`02`) debe entrenarse antes que los clasificadores.** M1 y M2 reciben como segunda entrada la hoja aislada que produce ese modelo, por lo que los notebooks `03` y `04` lo requieren.

Los notebooks `08` a `11` tienen un coste computacional elevado: una ejecución completa de la ablación requiere alrededor de un día de GPU. Guardan los resultados por configuración y semilla en un CSV compartido y omiten las combinaciones ya calculadas, de modo que pueden reanudarse tras una desconexión de Colab. Se recomienda almacenar ese CSV en Google Drive para conservarlo entre sesiones.

## Notebooks

| Notebook | Produce |
|---|---|
| `01_preparacion_datos` | `splits/` |
| `02_entrenamiento_segmentacion` | `model_seg.keras`, `M_seg_curves.png` |
| `03_entrenamiento_m1_estado_sanitario` | `model1_binary.keras`, `class_indices_model1_binary.json` |
| `04_entrenamiento_m2_patogeno` | `model2_pathogen.keras`, `class_indices_model2_pathogen.json` |
| `05_evaluacion_modelos` | `training_metrics.json`, matrices de confusión |
| `06_exportacion_tflite` | `*.tflite` en float32 e int8, `model_metadata.json`, `labels_*.txt` |
| `07_validacion_frente_a_experto` | `comparacion_app_vs_experto.json`, `validacion_experto_predicciones.csv` |
| `08_diagnostico_baselines` | `diagnostico_m2.csv` |
| `09_ablacion_presupuesto_reducido` | `baselines_m2.csv`, `ablation_m2.csv` |
| `10_verificacion_presupuesto_completo` | `verificacion_full_m2.csv` |
| `11_ablacion_presupuesto_completo` | `ablation_full_m2.csv` |
| `12_calibracion_probabilidades` | `calibracion.json`, `calibracion.csv`, diagramas de confiabilidad |
| `13_evaluacion_variantes_exportadas` | `evaluacion_variantes.csv`, `.json`, `evaluacion_variantes_mseg.csv`, `.json` |
| `scripts/costo_computacional.py` (local) | `costo_computacional.csv`: parámetros, MACs y tamaño de la Tabla 3 |

El notebook `13` necesita los nueve artefactos de modelo (tres `.keras` y seis `.tflite`) y, para la sección del
segmentador, `splits/masks/` y `splits/masks_soycotton/`. Su celda de descubrimiento los localiza en Drive,
imprime un inventario de lo encontrado y se detiene si falta alguno de los artefactos de M1 o M2. Si no
encuentra los artefactos del segmentador, evalúa M1 y M2 y omite esa sección.

## Máscaras de segmentación

El segmentador se entrena con dos conjuntos de máscaras COCO que el notebook `02` fusiona en una única clase *hoja*:

| Origen | Ruta esperada |
|---|---|
| Máscaras propias anotadas en Roboflow | `training/splits/masks/` con `_annotations.coco.json` |
| Conjunto SoyCotton | `training/splits/masks_soycotton/annotations/` y `.../images/` |

La celda de descarga del notebook `01` reproduce esa estructura.

## Despliegue de los modelos

Tras ejecutar el notebook `06`, los artefactos quedan en `training/outputs/`. Este script los coloca donde los esperan la aplicación y el backend, creando los directorios que falten:

```bash
python scripts/desplegar_modelos.py
```

Si falta algún artefacto en el origen, el script se detiene antes de copiar. La opción `--origen` permite leer los artefactos desde otra carpeta.

| Artefacto | Destino en la app | Destino en el backend |
|---|---|---|
| `model_seg_int8.tflite` | `seg/model_seg.tflite` | `segmentation/model_int8.tflite` |
| `model_seg.tflite` | — | `segmentation/model.tflite` |
| `model1_int8.tflite` | `hs/model.tflite` | `health/model_int8.tflite` |
| `model1.tflite` | — | `health/model.tflite` |
| `model2.tflite` | `pd/model_unquant.tflite` | `disease/model.tflite` |
| `model2_int8.tflite` | — | `disease/model_int8.tflite` |

La asignación se basa en la medición del notebook `13`. El segmentador y M1 se despliegan en **int8**, porque la cuantización reduce su métrica en 0.005 o menos. M2 se despliega en **float32**, porque la cuantización reduce su F1 en 0.040 en la etapa que determina la categoría de afección.

`app/assets/models/` se versiona mediante Git LFS y se obtiene al clonar. **`models/` no se versiona**, porque ocupa unos 270 MB de los que el backend solo carga una parte; el script debe ejecutarse tras clonar. Sin esa carpeta, `python server.py` se detiene al construir el registro de modelos:

```
ValueError: Could not open '...\models\health\model_int8.tflite'.
```

## Medición en dispositivo

Latencia y memoria se midieron fuera del repositorio con la herramienta oficial de TensorFlow Lite:

```bash
adb push benchmark_model /data/local/tmp/
adb push model_seg_int8.tflite /data/local/tmp/
adb shell chmod +x /data/local/tmp/benchmark_model
adb shell "/data/local/tmp/benchmark_model \
  --graph=/data/local/tmp/model_seg_int8.tflite \
  --num_threads=4 --num_runs=50 --warmup_runs=10 \
  --report_peak_memory_footprint=true"
```

De la salida se leen `Inference (avg)` en microsegundos y `Overall peak memory footprint` en megabytes.

## Variabilidad entre ejecuciones

El entrenamiento es determinista en la partición (semilla 42) pero no en el resultado: la no determinación de cuDNN y el orden de reducción en GPU introducen variación entre corridas. La desviación estándar observada entre semillas en el estudio de ablación es de unos **0.005 de F1**; las diferencias inferiores a ese valor no deben interpretarse como efectos.
