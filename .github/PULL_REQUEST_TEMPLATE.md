## Qué cambia

<!-- Descripción breve del cambio y del motivo. -->

## Por qué

<!-- Issue relacionado, o el problema que resuelve. Usa "Closes #N" si procede. -->

## Cómo se verificó

<!-- Comandos ejecutados, pruebas añadidas o pasos manuales de comprobación. -->

## Lista de comprobación

- [ ] `dart format --set-exit-if-changed lib` y `flutter analyze` pasan en `app/`
- [ ] `ruff check backend scripts` y `ruff format --check backend scripts` pasan
- [ ] `python -m pytest -q -p no:anyio tests` pasa en `backend/`
- [ ] `python scripts/validar_notebooks.py` pasa
- [ ] Si el cambio afecta a resultados documentados, se actualizó [`docs/trazabilidad.md`](../blob/main/docs/trazabilidad.md)
- [ ] Si cambian las recomendaciones fitosanitarias, se revisó su respaldo agronómico
