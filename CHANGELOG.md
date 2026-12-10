# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).
El proyecto sigue [versionado semántico](https://semver.org/lang/es/).

## [No publicado]

## [1.0.0] — 2026-12-10

Versión citada en el artículo *Visión computacional móvil para triaje y cuantificación del daño foliar en soya* (Jaldin Torrico y Ramírez Vallejos, 2026), Revista 3i, 5(2), 225–246, [doi:10.70448/revista3i.v5i2.231](https://doi.org/10.70448/revista3i.v5i2.231). Los resultados numéricos que respaldan el artículo se adjuntan a este release.

### Añadido

- Cascada de tres modelos: segmentación hoja–fondo (U-Net con codificador ResNet50) y dos clasificadores de doble entrada con codificador compartido, uno de estado sanitario (EfficientNetB1) y otro de categoría de afección foliar (EfficientNetB0).
- Cinco categorías operativas de afección foliar: bacterianas, fúngicas, plagas o insectos, roya y virales.
- Estimación de la severidad foliar como porcentaje del área afectada mediante reglas de color en CIELab, desagregada en clorosis, necrosis y pérdida de tejido foliar.
- Configuración desplegada con el segmentador y M1 en int8 y M2 en float32. Las salidas cuantizadas se convierten con los parámetros del tensor, `(q − zero_point) × scale`.
- Aplicación Flutter para Android con inferencia local en TensorFlow Lite y orientaciones fitosanitarias complementarias, basadas en una base de conocimiento (`schema_version` 3.0) y en información meteorológica de Open-Meteo. El sistema no calcula dosis, intervalos ni mezclas de productos. Las coordenadas se envían a Open-Meteo redondeadas a dos decimales.
- Backend FastAPI opcional con los mismos modelos, distribuible en Docker. Valida el tamaño, el formato y la resolución de la imagen y el rango de las coordenadas, y añade cabeceras de seguridad a las respuestas.
- Trece notebooks de reproducción, desde la preparación de datos hasta la evaluación de las variantes exportadas de los tres modelos.
- Scripts de apoyo: `costo_computacional.py` (Tabla 3 del artículo), `verificar_paridad.py` (equivalencia de la des-cuantización con el intérprete de TensorFlow Lite), `desplegar_modelos.py` (distribución de los modelos a la aplicación y al backend) y `validar_notebooks.py`.
- Pruebas automatizadas del backend (`backend/tests/`), que cubren las propiedades de la inferencia descritas en el artículo y el contrato de la API, y de la aplicación (`app/test/`).
- Entorno reproducible: `requirements.in` declara las dependencias directas y `requirements.txt` las fija por completo. El entorno de entrenamiento reproduce Google Colab 2026.07 con GPU T4 (TensorFlow 2.20.0, Keras 3.13.2).
- Integración continua en GitHub Actions: análisis de la aplicación con Flutter 3.44.6, lint, formato y pruebas del backend, auditoría de dependencias con `pip-audit` y validación de los notebooks.
- Documentación en `docs/`: arquitectura, reproducibilidad, trazabilidad entre las afirmaciones del artículo y su evidencia, y tarjetas del modelo y del conjunto de datos.
- Metadatos de citación en `CITATION.cff` y `codemeta.json`.
- Conjunto de datos curado y modelos entrenados publicados en Hugging Face, y archivos de resultados adjuntos a este release.

[No publicado]: https://github.com/alejandroramirezucb/glycine-vision-dss/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/alejandroramirezucb/glycine-vision-dss/releases/tag/v1.0.0
