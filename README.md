# BASD-CMIP6-PE

**Acceso programático, recorte espacial y estandarización CF-1.7 en R de proyecciones climáticas diarias CMIP6 corregidas por sesgo para el Perú y Ecuador (`basdcmip6pe`).**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)
[![R >= 4.2.0](https://img.shields.io/badge/R-%3E%3D%204.2.0-276DC3.svg)](https://www.r-project.org/)
[![Standard: CF-1.7](https://img.shields.io/badge/NetCDF-CF--1.7-2E8B57.svg)](https://cfconventions.org/)
[![Dataset DOI](https://img.shields.io/badge/Dataset%20DOI-10.5880%2FPIK.2023.001-0072B2.svg)](https://doi.org/10.5880/PIK.2023.001)

---

## Descripción

**BASD-CMIP6-PE** (implementado mediante el paquete R `basdcmip6pe`) facilita la consulta, descarga y procesamiento geoespacial del producto hidroclimático diario corregido por sesgo y reducido estadísticamente de escala generado por el *Potsdam Institute for Climate Impact Research* ([DOI: 10.5880/PIK.2023.001](https://doi.org/10.5880/PIK.2023.001)). El dominio cubre el territorio continental e hidrográfico del Perú y Ecuador (`19°S–2°N`, `82°W–67°W`) a una resolución espacial de `0.1°` (~10 km) en `EPSG:4326`, abarcando series diarias de precipitación (`pr`) y temperaturas del aire cerca de la superficie (`tas`, `tasmax`, `tasmin`) para el período histórico (`1850–2014`) y los escenarios `ssp126`, `ssp370` y `ssp585` (`2015–2100`).

El paquete resuelve las limitaciones operativas asociadas al manejo directo del repositorio remoto —fragmentación en bloques decenales, ausencia de servicios OPeNDAP y presencia de metadatos con codificación dependiente de plataforma— mediante un flujo S3 desacoplado. Gestiona descargas verificadas por caché HTTP `HEAD`, ejecuta recortes espaciales por coordenadas de estaciones o cuencas hidrográficas y exporta archivos NetCDF conformes con **CF-1.7** y unidades ASCII **UDUNITS-2** (`mm`, `degC`), directamente interoperables con R (`terra`, `stars`), Python (`xarray`), CDO, NCO y sistemas SIG.

## Funcionalidades principales

- **`basd_catalog()`**: Inspección dinámica de los índices remotos en PIK Potsdam filtrada por modelos GCM, escenarios de emisión, variables y rangos de años sin transferir archivos.
- **`basd_plan()`**: Construcción de planes de ejecución (`basd_plan`) que resuelven intersecciones temporales (`year`, `period`, `periods`), validan coordenadas dentro del dominio y estiman el volumen y tiempo de transferencia.
- **`basd_download()`**: Ejecución de descargas por lotes con control de integridad mediante cabeceras HTTP `HEAD`, recorte espacial integrado y eliminación opcional de archivos regionales crudos (`keep_raw = FALSE`).
- **`basd_crop()`**: Extracción espacial sobre archivos NetCDF locales hacia coordenadas individuales (`lon`, `lat`), redes de estaciones (`point` con enmascaramiento opcional `mask_points = TRUE`) o polígonos vectoriales (`.shp`, `.gpkg`, `sf`, `SpatVector`).
- **Estandarización CF-1.7**: Depuración de etiquetas GDAL heredadas no UTF-8 e incorporación de metadatos estandarizados (`standard_name`, `long_name`, `units`, `cell_methods` e historial ISO 8601).

## Instalación

Instalar el paquete directamente desde GitHub empleando `devtools` o `remotes`:

```r
if (!requireNamespace("devtools", quietly = TRUE)) {
  install.packages("devtools")
}

devtools::install_github("RonaldoAG/R-BASD-CMIP6-PE")
```

En Linux y macOS se requieren las bibliotecas de sistema estándar empleadas por `terra`, `sf` y `ncdf4` (`GDAL`, `GEOS`, `PROJ`, `NetCDF` y `UDUNITS-2`).

## Ejemplo de uso

```r
library(basdcmip6pe)

# 1. Ejemplo inmediato sin conexión con los datos de prueba incluidos en el paquete
sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
out_nc <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = file.path(tempdir(), "piura_pr_cf17.nc")
)
terra::rast(out_nc)

# 2. Planificación y recorte por cuenca hidrográfica desde el repositorio remoto
shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")

plan <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = c("pr", "tas"),
  period      = c(2020, 2025),
  vector_file = shp_piura,
  location    = file.path(tempdir(), "cmip6_piura")
)
print(plan)

# Ejecutar transferencia, recorte por cuenca y normalización CF-1.7
# res <- basd_download(plan, keep_raw = FALSE)
```

## Documentación

El repositorio incluye guías técnicas y secuencias prácticas de análisis:

- **Reporte guía y metodología**: [docs/reporte_guia_basdcmip6pe.pdf](docs/reporte_guia_basdcmip6pe.pdf) | [docs/reporte_guia_basdcmip6pe.html](docs/reporte_guia_basdcmip6pe.html) ([fuente Quarto](docs/reporte_guia_basdcmip6pe.qmd)).
- **Viñeta del paquete**: [vignettes/getting-started.Rmd](vignettes/getting-started.Rmd).
- **Ejemplos aplicados**:
  - [examples/01_catalogo_y_planificacion.R](examples/01_catalogo_y_planificacion.R): consulta del catálogo y planificación multi-período.
  - [examples/02_extraccion_puntual_y_multipunto.R](examples/02_extraccion_puntual_y_multipunto.R): extracción para estaciones puntuales y multipunto.
  - [examples/03_recorte_cuenca_vectorial.R](examples/03_recorte_cuenca_vectorial.R): recorte espacial mediante Shapefile y objetos `sf`.
  - [examples/04_recorte_local_y_auditoria_cf17.R](examples/04_recorte_local_y_auditoria_cf17.R): recorte local reproducible e inspección de atributos CF-1.7.
- **Script demostrativo integral**: [scripts/demo_integral_basdcmip6pe.R](scripts/demo_integral_basdcmip6pe.R).

## Autores

- **Ronaldo Anticona Guillen**
- **Harold Llauca Soto**

## Citación y licencia

Para citar este software en trabajos académicos o técnicos (formato APA 7.ª edición), ejecute `citation("basdcmip6pe")` en R e incluya la referencia del conjunto de datos original:

- Anticona Guillen, R., & Llauca Soto, H. (2026). *basdcmip6pe: Bias-adjusted CMIP6 daily climate data for Peru and Ecuador* (Version 0.2.0) [Computer software]. https://github.com/RonaldoAG/R-BASD-CMIP6-PE
- Fernandez-Palomino, C. A., Hattermann, F. F., Krysanova, V., Lange, S., Rietbroek, R., Lavado-Casimiro, W., Huerta, A., & Rau, P. (2023). *BASD-CMIP6-PE: Bias-adjusted and statistically downscaled CMIP6 projections over Peru and Ecuador* (Version 1.0) [Data set]. GFZ Data Services. https://doi.org/10.5880/PIK.2023.001

Este proyecto se distribuye bajo la **Licencia MIT**. Consulte [LICENSE.md](LICENSE.md) para el texto legal completo.
