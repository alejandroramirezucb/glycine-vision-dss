# Política de seguridad

## Versiones soportadas

| Versión | Soporte |
|---|---|
| `main` | Activo |
| Etiquetas anteriores | Sin soporte |

## Reportar una vulnerabilidad

**No abras una incidencia pública para reportar una vulnerabilidad.**

Escribe a **alejandroramirezvallejos@gmail.com** con:

- El tipo de vulnerabilidad y el componente afectado.
- Pasos para reproducirla.
- El impacto que consideras posible.
- Cualquier mitigación que hayas identificado.

| Etapa | Plazo |
|---|---|
| Acuse de recibo | 48 horas |
| Evaluación inicial | 7 días |
| Parche o plan de acción | 30 días, según la severidad |

## Modelo de amenaza

### Imágenes y privacidad

La inferencia ocurre íntegramente en el dispositivo: las imágenes **no se transmiten**. El backend FastAPI es opcional y no forma parte del flujo de la aplicación; cuando se usa, procesa las imágenes en memoria y no las persiste.

### Servicio climático

A Open-Meteo se envían únicamente coordenadas geográficas, redondeadas a dos decimales (alrededor de 1 km) tanto en la aplicación como en el backend. No se transmite ninguna imagen ni dato personal. La petición no lleva credenciales, por lo que no hay secretos que filtrar por esta vía.

### Modelos

Los modelos TFLite se empaquetan con la aplicación y **no se actualizan de forma remota**. No existe un canal de actualización over-the-air que pudiera usarse para introducir un modelo manipulado.

### Backend FastAPI

Estas son las condiciones bajo las que se distribuye, y son deliberadas:

- Escucha en `0.0.0.0:8001` y **no implementa autenticación**. Está pensado para uso local o tras un proxy inverso con TLS y control de acceso. **No lo expongas directamente a internet.**
- CORS se restringe a `localhost` salvo que se defina `CORS_ORIGINS`.
- Las cargas se limitan a 10 MB por defecto (`MAX_UPLOAD_BYTES`) y se leen solo hasta ese límite. Las imágenes de más de 50 megapíxeles se rechazan antes de reservar memoria para decodificarlas, y las aceptadas se reescalan a 400 px de lado máximo.
- La latitud y la longitud se validan dentro de [−90, 90] y [−180, 180].
- Las respuestas llevan `X-Content-Type-Options: nosniff`, `Cache-Control: no-store`, `X-Frame-Options: DENY` y `Referrer-Policy: no-referrer`, y solo incluyen los campos documentados en el `README`.
- La integración continua audita las dependencias del backend con `pip-audit`.

## Fuera de alcance

Lo siguiente no se considera vulnerabilidad de seguridad, aunque sí puede ser una incidencia legítima:

- Un diagnóstico incorrecto o una estimación de severidad imprecisa. Son limitaciones del modelo, documentadas en [`docs/model-card.md`](docs/model-card.md).
- La ausencia de autenticación en el backend cuando se despliega tal cual, dado que está documentada arriba.
- Que las recomendaciones fitosanitarias no se ajusten a una normativa local concreta. El sistema declara explícitamente que son orientativas.
- Las vulnerabilidades conocidas en las versiones de `training/requirements.txt`. Ese lock reproduce a propósito el entorno de Google Colab 2026.07 en que se entrenaron los modelos publicados, solo sirve para reproducir el estudio en Colab y no lo usan la aplicación ni el backend.
