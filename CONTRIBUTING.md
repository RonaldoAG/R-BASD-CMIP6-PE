# Guía de Contribución — BASD-CMIP6-PE

Las contribuciones orientadas a corregir errores, optimizar el procesamiento geoespacial o ampliar las capacidades analíticas de `basdcmip6pe` son bienvenidas.

## Criterios Técnicos del Dominio

Cualquier modificación debe preservar las especificaciones del conjunto de datos **BASD-CMIP6-PE** y de las convenciones **CF-1.7**:

- **Dominio geográfico**: Perú y Ecuador (`19°S` a `2°N`, `82°W` a `67°W`), resolución espacial de `0.1°` y frecuencia diaria.
- **Sistema de referencia espacial**: `EPSG:4326` (WGS84).
- **Unidades estandarizadas (UDUNITS-2 ASCII)**: `mm` para precipitación (`pr`) y `degC` para temperaturas (`tas`, `tasmax`, `tasmin`).
- **Reproducibilidad**: No utilizar rutas locales absolutas; escribir salidas temporales en `tempdir()` y referenciar archivos de prueba con `system.file(..., package = "basdcmip6pe")`.

## Flujo de Trabajo para Pull Requests

1. Reportar defectos o proponer mejoras en [GitHub Issues](https://github.com/RonaldoAG/R-BASD-CMIP6-PE/issues) incluyendo un ejemplo mínimo reproducible.
2. Crear una rama específica a partir de `main` y documentar cualquier cambio en funciones o argumentos con `roxygen2` (`devtools::document()`).
3. Incorporar pruebas unitarias en `tests/testthat/`.
4. Verificar que `devtools::check()` finalice sin errores ni advertencias antes de enviar el *Pull Request*.
