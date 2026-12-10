---
license: unknown
pipeline_tag: image-classification
tags:
- agriculture
- plant-disease
- soybean
- computer-vision
- tensorflow-lite
- edge-ai
language:
- es
base_model:
- google/efficientnet-b0
- google/efficientnet-b1
---

# Glycine Vision: modelos de triaje fitosanitario en soya

Modelos del sistema **Glycine Vision**, un asistente móvil de apoyo al triaje fitosanitario en soya (*Glycine max*) que segmenta la hoja, determina su estado sanitario, asigna la categoría de afección y estima la severidad foliar con inferencia local en el dispositivo.

Entrenados sobre [`soybean_image_dataset`](https://huggingface.co/datasets/alejandroramirezucb/soybean_image_dataset). Código y notebooks de reproducción en [glycine-vision-dss](https://github.com/alejandroramirezucb/glycine-vision-dss).

> **Herramienta de apoyo al triaje**, no un sustituto del criterio agronómico ni del diagnóstico de laboratorio. Véanse [Limitaciones](#limitaciones).

## Arquitectura

```
imagen ─> Shades-of-Gray ─> M_seg ─> hoja aislada ─> M1 ─┬─ sana ──> fin
                                                          │
                                                          └─ enferma ─> M2 ─> severidad CIELab
```

| Modelo | Arquitectura | Entrada | Salida |
|---|---|---|---|
| **M_seg** | U-Net con codificador ResNet50 | 256 × 256 | Máscara hoja–fondo |
| **M1** | EfficientNetB1, doble entrada | 240 × 240 | Sana o enferma |
| **M2** | EfficientNetB0, doble entrada | 224 × 224 | Cinco categorías de afección foliar |

M1 y M2 reciben **dos entradas**: la imagen normalizada y la hoja aislada mediante la máscara de M_seg. Ambas ramas comparten codificador y sus vectores se concatenan antes de la cabeza de clasificación.

La severidad no la produce una red: se calcula con reglas de color en CIELab dentro de la región segmentada, lo que la hace auditable píxel a píxel.

## Archivos

| Archivo | Variante | Tamaño (MB, 1 MB = 10⁶ bytes) |
|---|---|---|
| `model_seg.keras` | Keras | 515.87 |
| `model_seg.tflite` · `model_seg_int8.tflite` | TFLite float32 · int8 | 175.38 · 44.66 |
| `model1_binary.keras` | Keras | 63.34 |
| `model1.tflite` · `model1_int8.tflite` | TFLite float32 · int8 | 28.77 · 9.35 |
| `model2_pathogen.keras` | Keras | 50.70 |
| `model2.tflite` · `model2_int8.tflite` | TFLite float32 · int8 | 18.73 · 6.15 |
| `labels_m1.txt` · `labels_m2.txt` | Orden de clases | — |
| `model_metadata.json` | Contrato de entradas y salidas | — |

## Desempeño

Sobre los conjuntos de prueba reservados (Tabla 1 del artículo):

| Modelo | Métrica | Valor | IC 95 % |
|---|---|---|---|
| M_seg | Recall de hoja (Dice; IoU) | 0.974 (0.885; 0.808) | — |
| M1 | Exactitud (recall clase enferma) | 0.980 (1.000) | 0.960–0.995 |
| M2 | Exactitud / F1 macro | 0.969 / 0.968 | 0.949–0.986 |

**Calibración.** M1 tiene un ECE de 0.011 y un Brier de 0.016, con una confianza media de 0.986 frente a 0.980 de exactitud. M2 tiene un ECE de 0.039 y un Brier de 0.049, con una confianza media de 0.935 frente a 0.969. El error máximo de calibración alcanza 0.63 en M1 y 0.55 en M2, en intervalos de confianza con pocas observaciones, así que las probabilidades individuales deben interpretarse con cautela. La confianza mostrada es una salida del modelo, no una probabilidad fitopatológica confirmada.

**Costo en dispositivo.** En un Xiaomi 2203129G de gama media, con variantes int8, cuatro hilos y `benchmark_model` de TensorFlow Lite: 126 ms (M_seg), 19 ms (M1) y 12 ms (M2), con picos de memoria de 120, 54 y 40 MB. Son mediciones de cada modelo por separado, no del flujo extremo a extremo de la configuración desplegada.

### Efecto de la cuantización

| Modelo | Keras | TFLite float32 | TFLite int8 |
|---|---|---|---|
| M1 (F1) | 0.980 | 0.980 | 0.975 (−0.005) |
| M2 (F1) | 0.968 | 0.968 | 0.928 (−0.040) |
| M_seg (recall de hoja) | 0.9739 | 0.9739 | 0.9736 (−0.0003) |

La conversión a float32 conserva las métricas. La cuantización entera apenas cambia M_seg y M1 y le cuesta 0.040 de F1 a M2, así que la **configuración desplegada** usa M_seg y M1 en int8 y **M2 en float32**.

## Preprocesamiento

Las métricas reportadas corresponden a este preprocesamiento, que debe reproducirse con exactitud.

1. **Shades-of-Gray** sobre la imagen RGB: norma de Minkowski *p* = 6, con la ganancia acotada a [0.6, 1.6].
2. **M_seg** sobre la imagen normalizada a 256 × 256, dividida entre 255. Se conserva el mayor componente conexo y, además, los que alcanzan al menos el 15 % de su área.
3. **Hoja aislada**: la imagen normalizada con el fondo puesto a cero según la máscara.
4. M1 y M2 reciben la imagen normalizada y la hoja aislada **en el rango [0, 255]**. Las redes EfficientNet incluyen su propia capa de reescalado: no debe aplicarse ninguna normalización adicional.

La implementación de referencia está en `backend/inference/` del repositorio.

## Uso previsto

Herramienta de apoyo al triaje y al monitoreo foliar, orientada a indicar qué hojas requieren atención y con qué prioridad. Las orientaciones fitosanitarias que genera el sistema son información complementaria, no una prescripción agronómica; una predicción no basta para decidir la aplicación de un producto.

## Limitaciones

- Entrenados con un corpus que combina ocho fuentes públicas, con **particiones no estratificadas por procedencia**: las métricas reflejan el desempeño interno del corpus, no la generalización a dominios nuevos.
- La evaluación emplea imágenes de fuentes públicas; la aplicabilidad a las condiciones de campo de **Santa Cruz (Bolivia)** queda fuera del alcance del estudio.
- La verdad de campo de la categoría de afección proviene de las etiquetas del conjunto de datos, no de diagnóstico de laboratorio. Las cinco clases son categorías operativas, no una taxonomía patogénica: la roya es un hongo pero se mantiene separada de las demás fúngicas, y plagas/insectos corresponde a daño por artrópodos, no a un patógeno.
- Los umbrales CIELab de severidad son fijos y requieren recalibración ante condiciones de captura distintas.
- El desempeño puede degradarse bajo iluminación extrema u oclusión foliar severa.
- **Cinco categorías cerradas.** Una enfermedad fuera de ellas se asignará a la más parecida, posiblemente con confianza alta.

## Licencia

Los modelos derivan de un conjunto de datos con licencias mixtas, que incluye una fuente **CC BY-NC-SA 4.0** y dos sin licencia declarada. En consecuencia se distribuyen para **investigación académica, sin uso comercial**; véase la [tarjeta del conjunto de datos](https://huggingface.co/datasets/alejandroramirezucb/soybean_image_dataset). El código del proyecto se publica bajo MIT.

## Cita

> Jaldin Torrico, E., & Ramírez Vallejos, A. (2026). Visión computacional móvil para triaje y cuantificación del daño foliar en soya. *Revista 3i Ingeniería, Innovación, Investigación*, *5*(2), 225–246. https://doi.org/10.70448/revista3i.v5i2.231

Modelos:

> Jaldín Torrico, E., & Ramírez Vallejos, A. (2026b). *Glycine Vision: modelos de triaje fitosanitario en soya* [Modelo]. Hugging Face. https://huggingface.co/alejandroramirezucb/glycine-vision-models
