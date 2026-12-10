# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).
El proyecto sigue [versionado semántico](https://semver.org/lang/es/).

## [No publicado]

## [1.0.0] — 2026-12-10

Versión citada en el artículo *Visión computacional móvil para triaje y cuantificación del daño foliar en soya* (Jaldin Torrico y Ramírez Vallejos, 2026), Revista 3i, 5(2), 225–246, [doi:10.70448/revista3i.v5i2.231](https://doi.org/10.70448/revista3i.v5i2.231). Los resultados numéricos que respaldan el artículo se adjuntan a este release.

### Añadido

- `codemeta.json`, generado desde `CITATION.cff` con `cffconvert -f codemeta -o codemeta.json`.
- Dependencias fijadas por completo, incluidas las transitivas: `backend/requirements.in` y `training/requirements.in` declaran las directas y `requirements.txt` es el lock que genera `uv pip compile`. El de entrenamiento reproduce el entorno de Colab 2026.07 en que se entrenaron los modelos publicados (TensorFlow 2.20.0, Keras 3.13.2), y los notebooks lo instalan en su primera celda.
- Cascada de tres modelos: segmentación hoja–fondo (U-Net ResNet50) y dos clasificadores de doble entrada, estado sanitario (EfficientNetB1) y categoría de afección foliar en cinco clases (EfficientNetB0).
- Estimación de severidad foliar por reglas de color en CIELab, con desagregación en clorosis, necrosis y pérdida de tejido foliar.
- Aplicación Flutter con inferencia local y orientaciones fitosanitarias complementarias que incorporan información meteorológica de Open-Meteo.
- Backend FastAPI opcional con los mismos modelos, distribuido en Docker.
- Trece notebooks de reproducción, de la preparación de datos a la evaluación de las variantes exportadas.
- Conjunto de datos curado y modelos entrenados publicados en Hugging Face; resultados numéricos adjuntos a este release.
- Integración continua en GitHub Actions: análisis de la app Flutter, lint y formato del backend con Ruff, y validación de los notebooks.
- `scripts/validar_notebooks.py`: comprueba que los notebooks sean JSON válido, que sus celdas de código tengan sintaxis correcta y que no contengan comentarios.
- Plantillas de incidencia y de pull request, `.editorconfig` y configuración de Ruff en `pyproject.toml`.
- El notebook 07 exporta `validacion_experto_predicciones.csv`, un manifiesto por hoja con la procedencia de cada imagen y la predicción de cada etapa de la cascada.
- El notebook 13 evalúa también el segmentador en sus tres variantes (Keras, TFLite float32 e int8) sobre el 25 % reservado de las máscaras COCO, porque int8 es la variante desplegada. Produce `evaluacion_variantes_mseg.csv` y `.json`.
- `backend/tests/test_articulo.py`: pruebas de lo que el artículo afirma sobre la inferencia (intervalos de severidad, severidad como porcentaje del área foliar, Shades-of-Gray con p = 6 y ganancias en [0.6, 1.6], hoja aislada, des-cuantización, mayor componente conexa y cascada que solo ejecuta M2 y la severidad cuando M1 clasifica la hoja como enferma). La integración continua las ejecuta.
- `scripts/costo_computacional.py`: cuenta los parámetros, mide los MACs con el perfilador de TensorFlow y toma el tamaño de los `.tflite`, y escribe `costo_computacional.csv`, que respalda la Tabla 3 del artículo.
- `scripts/verificar_paridad.py`: comprueba que la des-cuantización del backend reproduce exactamente la del intérprete de TensorFlow Lite.
- `scripts/desplegar_modelos.py`, en Python para que funcione igual en Windows, Linux y macOS: coloca los artefactos del notebook 06 donde los esperan la app y el backend, creando los directorios que falten.

### Cambiado

Respecto de la versión preliminar del repositorio, etiquetada como `v1.0-paper` el 2026-08-09, antes de la publicación del artículo:

- El notebook 07 calcula `patogeno_app` ejecutando la cascada real `M_seg → M1 → M2` en lugar de leerlo de un registro previo, y verifica que las hojas evaluadas por el experto no provengan del conjunto de entrenamiento.
- Las salidas cuantizadas se convierten con los parámetros reales del tensor, `(q − zero_point) × scale`, en el backend y en la aplicación. La fórmula anterior dividía entre 255 cuando la escala real es 1/256, un sesgo sistemático del 0.39 % en las confianzas mostradas.
- **La aplicación ya no calcula dosis, intervalos ni mezclas de productos.** La base de conocimiento pasa a `schema_version` 3.0 y entrega orientaciones de manejo cuya ejecución corresponde al profesional responsable, contra la etiqueta vigente y el registro del SENASAG.
- Las cinco clases de M2 se describen como **categorías operativas de afección foliar**, no como una taxonomía patogénica: la roya es un hongo pero se mantiene separada de las demás fúngicas, y plagas/insectos corresponde a daño por artrópodos.
- El componente de severidad atribuido a huecos internos pasa a llamarse **pérdida de tejido foliar** (`perforacion_pct`), en lugar de defoliación, que designa un fenómeno distinto.
- La documentación del proyecto se agrupa en `docs/`; las figuras del artículo pasan a `paper/figuras/` con las suplementarias anidadas.
- El backend adopta anotaciones de tipo de PEP 604 (`X | None`) y ordenación de importaciones conforme a Ruff.
- El recall de hoja del segmentador pasa de 0.977 a **0.974**. El suavizado `+1e-6` del notebook `05` convertía en acierto perfecto (`1e-6/1e-6 = 1.0`) una imagen cuya máscara de referencia estaba vacía; con 368 imágenes eso inflaba la media en exactamente 1/368. Dice e IoU no se veían afectados, porque en ese caso degenerado ambos dan ~0 con y sin suavizado. Ahora esas imágenes se descartan y el notebook informa cuántas.
- Las métricas del segmentador se citan desde `evaluacion_variantes_mseg.csv`, que evalúa las tres variantes exportadas sobre el mismo conjunto reservado, en lugar de `mseg_test_metrics.json`.
- La documentación, el `README` y `CITATION.cff` se alinean con el artículo publicado: título, numeración de tablas (la ablación es la Tabla 6 y el segmentador por variante, la Tabla 5), errores de severidad en puntos porcentuales y tamaños de modelo en megabytes decimales.
- Las latencias de `benchmark_model` se informan por modelo y no se suman como tiempo extremo a extremo, porque corresponden a las variantes int8 medidas por separado y no a la configuración mixta de la aplicación.
- El `README` enlaza el artículo por su DOI en lugar del manuscrito.
- La integración continua fija Flutter 3.44.6 para que el análisis de la app no dependa de la última versión estable publicada.
- La aplicación muestra "Clasificando afección foliar..." y "No se detectaron afecciones foliares", en lugar de hablar de enfermedades, porque una de las cinco categorías corresponde a daño por plagas o insectos.
- El código de la aplicación se reorganiza en archivos de una sola responsabilidad: la normalización Shades-of-Gray, el filtrado de componentes conexas, la conversión a CIELab y las reglas climáticas quedan en funciones puras con pruebas en `app/test/`. El nivel de severidad y la ventana de aparición leen ahora las mismas reglas climáticas.
- La justificación de una prioridad indica "urgencia elevada por el clima" solo cuando el clima sube el nivel de severidad; antes también lo indicaba cuando lo bajaba.
- El backend se actualiza a FastAPI 0.167.0 y python-multipart 0.0.34, que corrigen vulnerabilidades conocidas de Starlette y python-multipart. Lee las cargas solo hasta el límite, rechaza imágenes de más de 50 megapíxeles, valida el rango de las coordenadas y añade cabeceras de seguridad. La creación de la API pasa a `backend/api.py`, con pruebas en `backend/tests/test_api.py`, y la integración continua audita las dependencias con `pip-audit`.
- La aplicación redondea las coordenadas a dos decimales antes de enviarlas a Open-Meteo, igual que el backend.

### Eliminado

- `DoseCalculator` y `TreatmentDose`, que calculaban cantidades de producto por hectárea.
- Los widgets `SeverityPanel` y `DiseaseSummaryBanner`, que no se referenciaban desde ninguna pantalla.
- `paper/articulo-cientifico.docx` y `paper/articulo-cientifico.pdf`: el artículo publicado se consulta en la revista.
- El campo "Área" de la pantalla de inicio, que no intervenía en ningún cálculo desde que se retiró la dosificación, y los datos de zonas y parches del resultado que la interfaz no mostraba. La API deja de devolver `zonas`, `total_patches`, `leaf_patches`, `patch_size`, `image_width`, `image_height`, `zone_count`, `max_severidad_pct` y `dewpoint_c`, que no estaban documentados ni se usaban.
- `app/assets/logo.png` y `app/assets/models/hs/threshold.json`, que se empaquetaban en la aplicación sin que el código los leyera. El umbral de M1 sigue en 0.5 en `LocalDiagnoser`.

[No publicado]: https://github.com/alejandroramirezucb/glycine-vision-dss/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/alejandroramirezucb/glycine-vision-dss/releases/tag/v1.0.0
