<div align="center">
  <img src="docs/assets/logo.png" alt="Glycine Vision DSS" width="160" />

  <h1>Glycine Vision DSS</h1>

  <p><strong>Sistema móvil de apoyo al triaje fitosanitario en soya (<em>Glycine max</em>): segmentación de la hoja, clasificación del estado sanitario y de la categoría de afección foliar, y cuantificación de la severidad, con inferencia en el propio dispositivo.</strong></p>

  <p>
    <a href="LICENSE"><img alt="Licencia MIT" src="https://img.shields.io/badge/c%C3%B3digo-MIT-blue.svg" /></a>
    <a href="https://github.com/alejandroramirezucb/glycine-vision-dss/actions/workflows/ci.yml"><img alt="Estado de CI" src="https://github.com/alejandroramirezucb/glycine-vision-dss/actions/workflows/ci.yml/badge.svg" /></a>
    <a href="https://huggingface.co/alejandroramirezucb/glycine-vision-models"><img alt="Modelos" src="https://img.shields.io/badge/modelos-Hugging%20Face-yellow.svg" /></a>
    <a href="https://huggingface.co/datasets/alejandroramirezucb/soybean_image_dataset"><img alt="Dataset" src="https://img.shields.io/badge/dataset-Hugging%20Face-yellow.svg" /></a>
    <a href="https://doi.org/10.5281/zenodo.25069898"><img alt="DOI" src="https://zenodo.org/badge/DOI/10.5281/zenodo.25069898.svg" /></a>
  </p>
</div>

---

La identificación de afecciones foliares en soya se basa habitualmente en la inspección visual o en el análisis de laboratorio, y la valoración visual de la severidad varía con la experiencia del evaluador. Glycine Vision encadena tres modelos que se ejecutan **en el propio dispositivo** y produce un resultado trazable sin transmitir la imagen.

Sobre conjuntos de prueba reservados alcanza **0.980** de exactitud en el estado sanitario y **0.969** en la categoría de afección foliar. Frente a un evaluador experto, la severidad estimada concuerda con **r = 0.953** y un MAE de 6.5 puntos porcentuales.

> **Herramienta de apoyo, no de diagnóstico.** Las recomendaciones son orientativas y no sustituyen al criterio agronómico ni al análisis de laboratorio. Léase [Uso responsable](#uso-responsable) antes de aplicar cualquier producto fitosanitario.

## Tabla de contenidos

- [Cómo funciona](#cómo-funciona)
- [Resultados](#resultados)
- [Inicio rápido](#inicio-rápido)
- [API del backend](#api-del-backend)
- [Reproducir el entrenamiento](#reproducir-el-entrenamiento)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Recursos publicados](#recursos-publicados)
- [Uso responsable](#uso-responsable)
- [Licencias](#licencias)
- [Cómo citar](#cómo-citar)

## Cómo funciona

<div align="center">
  <img src="docs/assets/pipeline.jpg" alt="Diagrama de actividad del sistema" width="760" />
</div>

El procesamiento consta de cuatro etapas, cada una de las cuales delimita la entrada de la siguiente.

| Etapa | Modelo | Entrada | Salida |
|---|---|---|---|
| Segmentación | U-Net con codificador ResNet50 | 256 × 256 | Máscara hoja–fondo |
| Estado sanitario | EfficientNetB1, doble entrada | 240 × 240 | Sana o enferma |
| Categoría de afección | EfficientNetB0, doble entrada | 224 × 224 | Cinco clases operativas |
| Severidad | Reglas de color en CIELab | Región segmentada | Porcentaje de área afectada |

**Doble entrada.** Cada clasificador recibe la imagen normalizada y la hoja aislada por el segmentador, con el fondo a cero. Ambas ramas comparten codificador y sus vectores se concatenan antes de la cabeza de clasificación. En el estudio de ablación, la hoja aislada es el componente de mayor aporte; sustituirla por la imagen sin segmentar produce un F1 inferior al de la configuración de una sola entrada.

**Severidad sin red neuronal.** El porcentaje de área afectada se calcula con umbrales sobre L\*, a\* y b\* dentro de la región segmentada, separando clorosis, necrosis y pérdida de tejido foliar. El procedimiento es interpretable y auditable a nivel de píxel, y sus umbrales requieren recalibración ante condiciones de captura sustancialmente distintas.

La aplicación consulta además Open-Meteo y una base de conocimiento para generar orientaciones fitosanitarias complementarias; las reglas climáticas pueden desplazar el nivel de severidad un escalón según la categoría, sin alterar la clasificación. Estas salidas son información de apoyo, no una prescripción agronómica.

## Resultados

| Modelo | Métrica | Valor | IC 95 % |
|---|---|---|---|
| Segmentador | Recall de hoja (Dice; IoU) | 0.974 (0.885; 0.808) | — |
| Estado sanitario | Exactitud (recall clase enferma) | 0.980 (1.000) | 0.960–0.995 |
| Categoría de afección | Exactitud / F1 macro | 0.969 / 0.968 | 0.949–0.986 |

Frente a un evaluador experto sobre 60 hojas, la severidad concordó con r = 0.953 y CCC = 0.923, con un MAE de 6.5 y un RMSE de 8.5 puntos porcentuales; el análisis de Bland–Altman muestra un sesgo de −5.4 puntos porcentuales, con límites de acuerdo entre −18.3 y 7.5. En la categoría de afección, la aplicación obtuvo 0.917 de exactitud y el evaluador 0.883 frente a las etiquetas del conjunto de datos, sin diferencia estadísticamente significativa (McNemar p = 0.754). Esto no permite afirmar superioridad del sistema sobre el evaluador.

En un Xiaomi 2203129G, con `benchmark_model` de TensorFlow Lite, cuatro hilos y las variantes int8 medidas por separado, la latencia media fue de 126 ms para el segmentador, 19 ms para M1 y 12 ms para M2. No es una medición extremo a extremo de la configuración que usa la aplicación, que ejecuta M2 en float32.

> Estas métricas provienen de un corpus que combina ocho fuentes públicas, con **particiones no estratificadas por procedencia**, por lo que reflejan el desempeño interno del corpus y no evidencia de generalización a dominios nuevos. Cada cifra es rastreable hasta el notebook que la produce en [`docs/trazabilidad.md`](docs/trazabilidad.md).

## Inicio rápido

### Aplicación

Requiere Flutter 3.x, Dart ≥ 3.0 y Android SDK ≥ 31. Los modelos se distribuyen con Git LFS, que debe instalarse antes de clonar el repositorio.

```bash
git lfs install
git clone https://github.com/alejandroramirezucb/glycine-vision-dss.git
cd glycine-vision-dss/app
flutter pub get
flutter run -d <id_del_dispositivo>
```

### Backend

Opcional: expone los mismos modelos por HTTP para integraciones. La app no lo necesita.

```bash
docker compose up --build
```

La API queda en `http://localhost:8001`. Para ejecutarlo sin Docker:

```bash
cd backend
python -m venv .venv && .venv/Scripts/Activate.ps1   # Linux y macOS: source .venv/bin/activate
pip install -r requirements.txt
python server.py
```

Los modelos del backend no se versionan y **deben generarse tras clonar** a partir de `training/outputs/`; sin ellos, el servidor no se inicia:

```bash
python scripts/desplegar_modelos.py
```

El detalle de qué variante va a cada destino y por qué está en [`docs/reproducibilidad.md`](docs/reproducibilidad.md).

| Variable de entorno | Valor por defecto | Descripción |
|---|---|---|
| `MODELS_DIR` | `../models` | Carpeta de la que se cargan los `.tflite` |
| `MAX_UPLOAD_BYTES` | `10485760` | Tamaño máximo de imagen aceptado |
| `CORS_ORIGINS` | *(vacío)* | Orígenes permitidos, separados por comas |

## API del backend

```bash
curl -X POST http://localhost:8001/api/diagnose \
  -F "image=@hoja.jpg" -F "lat=-17.78" -F "lon=-63.18"
```

Devuelve `enfermedades_detectadas`, `global_severity_pct`, `seg_mask` (máscara uint8 de 256 × 256 en base64) y `climate`.

## Reproducir el entrenamiento

Los notebooks se ejecutan en orden en Google Colab con GPU T4 y la versión de entorno de ejecución 2026.07. El segmentador debe entrenarse **antes** que los clasificadores, porque produce la hoja aislada que constituye su segunda entrada.

| Notebook | Propósito | Salidas |
|---|---|---|
| `01_preparacion_datos` | Descarga, filtros de calidad, deduplicación por MD5 y pHash, particiones | `splits/` |
| `02_entrenamiento_segmentacion` | U-Net ResNet50 sobre máscaras COCO fusionadas | `model_seg.keras` |
| `03_entrenamiento_m1_estado_sanitario` | EfficientNetB1 de doble entrada | `model1_binary.keras` |
| `04_entrenamiento_m2_patogeno` | EfficientNetB0 de doble entrada | `model2_pathogen.keras` |
| `05_evaluacion_modelos` | Métricas en test con IC 95 % por bootstrap | `training_metrics.json` |
| `06_exportacion_tflite` | Exportación float32 e int8, verificación de equivalencia | `*.tflite` |
| `07_validacion_frente_a_experto` | Cascada completa sobre las hojas evaluadas por el experto | `comparacion_app_vs_experto.json` |
| `08`–`11` | Baselines y ablación por componente, presupuesto reducido y completo | `ablation_full_m2.csv` |
| `12_calibracion_probabilidades` | ECE, MCE y Brier con diagramas de confiabilidad | `calibracion.json` |
| `13_evaluacion_variantes_exportadas` | Keras frente a TFLite float32 e int8, para los tres modelos | `evaluacion_variantes.csv`, `evaluacion_variantes_mseg.csv` |

El detalle de dependencias entre notebooks, las rutas de datos y el procedimiento de despliegue están en [`docs/reproducibilidad.md`](docs/reproducibilidad.md).

## Estructura del repositorio

```
glycine-vision-dss/
├── app/                  Aplicación Flutter (dominio · aplicación · infraestructura · presentación)
│   └── assets/models/    Modelos desplegados en el dispositivo (Git LFS)
├── backend/              Servicio FastAPI e implementación de referencia de la inferencia
├── training/notebooks/   Notebooks 01–13 de reproducción
├── scripts/              Utilidades de validación y mantenimiento
├── docs/                 Tarjetas de datos y modelos, trazabilidad, arquitectura
├── paper/figuras/        Figuras del artículo
└── .github/workflows/    Integración continua
```

La implementación de referencia de la inferencia se encuentra en `backend/inference/`, que define el preprocesamiento, los umbrales y el encadenamiento; la aplicación reproduce ese comportamiento.

## Recursos publicados

| Recurso | Enlace |
|---|---|
| Conjunto de datos curado | [`soybean_image_dataset`](https://huggingface.co/datasets/alejandroramirezucb/soybean_image_dataset) |
| Modelos entrenados, float32 e int8 | [`glycine-vision-models`](https://huggingface.co/alejandroramirezucb/glycine-vision-models) |
| Resultados numéricos del artículo | [Release `v1.0.0`](https://github.com/alejandroramirezucb/glycine-vision-dss/releases/tag/v1.0.0) |
| Artículo publicado (Revista 3i, 2026) | [doi:10.70448/revista3i.v5i2.231](https://doi.org/10.70448/revista3i.v5i2.231) |

## Uso responsable

El sistema puede influir en decisiones de aplicación de fitosanitarios. Sus recomendaciones son orientativas, nunca prescriptivas:

- No reemplazan al agrónomo ni al diagnóstico de laboratorio.
- El sistema **no calcula dosis, intervalos ni mezclas**: entrega orientaciones de manejo cuya ejecución corresponde al profesional responsable, contra la etiqueta vigente y el registro del SENASAG.
- Deben considerarse el riesgo ambiental, la resistencia y la seguridad del aplicador.

La evaluación se realizó con imágenes de fuentes públicas; la aplicabilidad a las condiciones de campo de Santa Cruz (Bolivia) no forma parte del alcance de este estudio.

## Licencias

El proyecto combina tres componentes con condiciones distintas. No pueden unificarse bajo una sola licencia porque los datos derivan de fuentes de terceros con restricciones propias.

| Componente | Licencia | Alcance |
|---|---|---|
| Código (app, backend, notebooks) | [MIT](LICENSE) | Uso libre con atribución |
| Artículo publicado | CC BY 4.0 | Declarado en el propio artículo |
| Conjunto de datos curado | Indeterminada, no comercial | Véase [`docs/dataset-card.md`](docs/dataset-card.md) |
| Modelos entrenados | Heredan la condición del conjunto de datos | Uso académico |

El conjunto de datos hereda **CC BY-NC-SA 4.0** de PlantVillage e incluye dos fuentes sin licencia declarada, por lo que **no debe asumirse reutilizable comercialmente**.

## Cómo citar

Si usa este trabajo, cite el artículo:

> Jaldin Torrico, E., & Ramírez Vallejos, A. (2026). Visión computacional móvil para triaje y cuantificación del daño foliar en soya. *Revista 3i Ingeniería, Innovación, Investigación*, *5*(2), 225–246. https://doi.org/10.70448/revista3i.v5i2.231

```bibtex
@article{jaldin_ramirez_2026_glycine_vision,
  author  = {Jaldin Torrico, Edgar and Ramírez Vallejos, Alejandro},
  title   = {Visión computacional móvil para triaje y cuantificación del daño foliar en soya},
  journal = {Revista 3i Ingeniería, Innovación, Investigación},
  volume  = {5},
  number  = {2},
  pages   = {225--246},
  year    = {2026},
  doi     = {10.70448/revista3i.v5i2.231}
}
```

Para citar el software en la versión usada en el artículo:

```bibtex
@software{jaldin_ramirez_2026_glycine_vision_dss,
  author  = {Jaldín Torrico, Edgar and Ramírez Vallejos, Alejandro},
  title   = {Glycine Vision DSS},
  version = {1.0.0},
  year    = {2026},
  doi     = {10.5281/zenodo.25069899},
  url     = {https://github.com/alejandroramirezucb/glycine-vision-dss}
}
```

Los metadatos completos están en [`CITATION.cff`](CITATION.cff). Para contribuir, véase [`CONTRIBUTING.md`](CONTRIBUTING.md).
