# Arquitectura

Descripción del sistema y de las decisiones de diseño que lo sostienen, con su justificación y su coste.

## Visión general

<div align="center">
  <img src="assets/pipeline.jpg" alt="Diagrama de actividad del sistema" width="720" />
</div>

Tres componentes ejecutables comparten una misma definición de la inferencia:

| Componente | Tecnología | Rol |
|---|---|---|
| `app/` | Flutter, TensorFlow Lite | Producto final. Inferencia local, sin conexión |
| `backend/` | FastAPI, TensorFlow Lite | Implementación de referencia y API opcional |
| `training/` | Keras, Google Colab | Entrenamiento, evaluación y exportación |

`backend/inference/` es la **implementación de referencia** del preprocesamiento, los umbrales y el encadenamiento. La aplicación reproduce ese comportamiento en Dart y los notebooks lo reproducen en las celdas de evaluación, de modo que toda modificación debe trasladarse a los tres componentes.

## La cascada

```
imagen ─> Shades-of-Gray ─> M_seg ─> hoja aislada ─> M1 ─┬─ sana ──> fin
                                                          │
                                                          └─ enferma ─> M2 ─> severidad CIELab
```

| Etapa | Modelo | Entrada | Salida | Archivo |
|---|---|---|---|---|
| Normalización | Shades-of-Gray, p = 6 | RGB | RGB corregido | `preprocessor.py` |
| Segmentación | U-Net ResNet50 | 256 × 256 | Máscara binaria | `segmenter.py` |
| Estado sanitario | EfficientNetB1 | 240 × 240 × 2 | Sigmoide | `classifier.py` |
| Categoría de afección | EfficientNetB0 | 224 × 224 × 2 | Softmax de 5 | `classifier.py` |
| Severidad | Reglas CIELab | Región segmentada | Porcentaje y componentes | `leaf_analyzer.py` |

El encadenamiento lo orquesta `diagnosis.py`.

## Decisiones de diseño

### Por qué doble entrada

Los clasificadores reciben dos tensores: la imagen normalizada y esa misma imagen con el fondo puesto a cero según la máscara del segmentador. Ambas ramas pasan por **el mismo codificador** (una sola instancia de EfficientNet, con pesos compartidos) y sus vectores se concatenan antes de la cabeza de clasificación.

El estudio de ablación al presupuesto completo, con tres semillas, cuantifica la contribución de cada componente:

| Configuración | F1 macro | Δ |
|---|---|---|
| Completa | 0.969 ± 0.005 | — |
| Sin doble entrada | 0.965 ± 0.006 | −0.004 |
| Sin hoja aislada, segunda entrada cruda | 0.958 ± 0.003 | −0.011 |
| Sin Shades-of-Gray | 0.973 ± 0.007 | +0.004 |
| Sin promediado de pesos | 0.973 ± 0.005 | +0.004 |

El resultado principal corresponde a la tercera fila: alimentar la segunda rama con la imagen sin segmentar produce un F1 **inferior** al de la configuración de una sola entrada. El beneficio no procede de duplicar la capacidad, sino de la información complementaria que aporta la eliminación del fondo. Es el único componente cuyo efecto supera la variabilidad entre semillas.

Shades-of-Gray y el promediado exponencial de pesos no mejoran la exactitud en este conjunto de prueba. En el caso de Shades-of-Gray, el resultado es coherente con su propósito, que es aportar robustez ante variaciones de iluminación no representadas en este conjunto.

### Por qué la severidad no es una red

El porcentaje de área afectada se calcula con umbrales sobre L\*, a\* y b\* dentro de la región segmentada, separando clorosis, necrosis y pérdida de tejido foliar. La elección responde a tres criterios:

1. **Auditabilidad.** Cada píxel clasificado como sintomático puede señalarse en la superposición que se presenta a la persona usuaria, propiedad que no ofrece un modelo de regresión.
2. **Datos.** Entrenar una red de severidad requeriría anotaciones a nivel de píxel, que las fuentes del corpus no proporcionan.
3. **Coste.** No añade parámetros ni latencia.

Como contrapartida, **los umbrales son fijos**: están calibrados sobre las condiciones de captura del corpus y requieren reajuste ante cámaras o condiciones de iluminación sustancialmente distintas.

### Por qué la cuantización es mixta

| Modelo | Keras | TFLite float32 | TFLite int8 |
|---|---|---|---|
| M1 (F1) | 0.980 | 0.980 | 0.975 (−0.005) |
| M2 (F1) | 0.968 | 0.968 | 0.928 (−0.040) |

La conversión a float32 conserva las métricas, lo que verifica que la exportación no introduce error. El efecto de la cuantización entera es desigual: en M1 es despreciable y en M2 reduce el F1 en 0.040, en la etapa que determina la categoría de afección. El segmentador se evalúa en las mismas tres variantes sobre el 25 % reservado de las máscaras COCO, dado que la variante desplegada es la int8.

Las salidas enteras se convierten a probabilidad con los parámetros del tensor, `(q − zero_point) × scale`; en los modelos exportados, `scale = 1/256`. `scripts/verificar_paridad.py` comprueba la equivalencia con el intérprete de referencia de TensorFlow Lite.

En consecuencia, la configuración desplegada usa **el segmentador y M1 en int8 y M2 en float32**.

El conjunto representativo que calibra la cuantización se muestrea de forma **balanceada por clase** (`_cls_samples()` en el notebook `06`), porque un conjunto representativo compuesto por imágenes de una sola clase produce un modelo cuantizado que predice siempre esa clase.

### Por qué el clima no toca el diagnóstico

El servicio climático consulta la temperatura, la humedad relativa y la precipitación, y mediante reglas específicas por categoría desplaza el **nivel de severidad** un escalón y adelanta o retrasa la ventana estimada de aparición. En ningún caso modifica la categoría identificada.

La separación es deliberada: la clasificación debe poder auditarse frente a la imagen, y la incorporación de una señal externa impediría reproducirla.

## Arquitectura de la aplicación

`app/lib/` sigue una arquitectura limpia en cuatro capas, con la dependencia siempre hacia el dominio:

| Capa | Contiene | Depende de |
|---|---|---|
| `domain/` | Entidades y contratos | Nada |
| `application/` | Casos de uso | `domain` |
| `infrastructure/` | TFLite, Open-Meteo, base de tratamientos | `domain` |
| `presentation/` | Pantallas y widgets | `application`, `domain` |

Esta disposición permite sustituir la fuente climática o el motor de inferencia sin modificar la lógica de diagnóstico.

## Limitaciones

Las siguientes propiedades se derivan del diseño del sistema y delimitan su ámbito de aplicación.

- **Particiones no estratificadas por procedencia.** Las métricas reflejan el desempeño interno del corpus, no la generalización a dominios nuevos.
- **Umbrales CIELab fijos**, que requieren recalibración ante condiciones de captura distintas.
- **Modelos empaquetados, sin actualización remota.** Es una decisión de seguridad; la actualización de un modelo requiere distribuir una nueva versión de la aplicación.
- **Cinco categorías de afección cerradas.** Una afección no representada en ellas se asigna a la categoría más próxima, posiblemente con confianza alta.
