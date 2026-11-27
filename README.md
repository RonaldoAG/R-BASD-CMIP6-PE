# R-BASD-CMIP6-PE (`basdcmip6pe`)

**Librería en R para el acceso programático, descarga, recorte espacial y estandarización CF-1.7 del producto climático diario BASD-CMIP6-PE para el Perú y Ecuador.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)
[![R >= 4.2.0](https://img.shields.io/badge/R-%3E%3D%204.2.0-276DC3.svg)](https://www.r-project.org/)
[![Standard: CF-1.7](https://img.shields.io/badge/NetCDF-CF--1.7-2E8B57.svg)](https://cfconventions.org/)
[![Dataset DOI](https://img.shields.io/badge/Dataset%20DOI-10.5880%2Fpik.2023.001-0072B2.svg)](https://doi.org/10.5880/pik.2023.001)

---

## Descripción

**`basdcmip6pe`** es un paquete cliente en R orientado exclusivamente a la consulta, planificación, descarga y extracción espacial del conjunto de datos hidroclimáticos **BASD-CMIP6-PE** (*Bias-Adjusted and Statistically Downscaled CMIP6 Projections over Peru and Ecuador*), desarrollado por Fernandez-Palomino et al. (2023, 2024) en el *Potsdam Institute for Climate Impact Research* (PIK) y distribuido a través de *GFZ Data Services* ([DOI: 10.5880/pik.2023.001](https://doi.org/10.5880/pik.2023.001)). El paquete no genera las proyecciones ni ejecuta algoritmos de ajuste de sesgo o reducción de escala, sino que automatiza la obtención y el recorte de dicho producto sobre el dominio de Perú y Ecuador (`19°S–2°N`, `82°W–67°W`, resolución de `0.1°` en `EPSG:4326`), abarcando series diarias de precipitación (`pr`) y temperaturas del aire (`tas`, `tasmax`, `tasmin`) de 10 modelos CMIP6 para el período histórico (`1850–2014`) y los escenarios `ssp126`, `ssp370` y `ssp585` (`2015–2100`).

La librería abstrae la organización en bloques decenales del servidor remoto, la ausencia de servicios OPeNDAP y la presencia de metadatos con codificación dependiente de plataforma mediante un flujo S3 desacoplado. Gestiona transferencias verificadas por caché HTTP `HEAD`, recorta los archivos por coordenadas de estaciones o cuencas hidrográficas y exporta subconjuntos NetCDF conformes con **CF-1.7** y unidades ASCII **UDUNITS-2** (`mm`, `degC`), directamente utilizables en R (`terra`, `stars`), Python (`xarray`), CDO, NCO y sistemas SIG.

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

- **Ronaldo Anticona Guillen** (<ronaldoag1007@gmail.com>)
- **Harold Llauca Soto** (<hllauca@gmail.com>)

## Citación y licencia

Para citar este software en trabajos académicos o técnicos (formato APA 7.ª edición), ejecute `citation("basdcmip6pe")` en R e incluya las referencias del conjunto de datos y su artículo descriptivo:

- Anticona Guillen, R., & Llauca Soto, H. (2026). *basdcmip6pe: Bias-adjusted CMIP6 daily climate data for Peru and Ecuador* (Version 0.2.0) [Computer software]. https://github.com/RonaldoAG/R-BASD-CMIP6-PE
- Fernandez-Palomino, C. A., Hattermann, F. F., Krysanova, V., Vega-Jácome, F., Menz, C., Gleixner, S., & Bronstert, A. (2023). *BASD-CMIP6-PE: Bias-adjusted and statistically downscaled CMIP6 projections over Peru and Ecuador* [Data set]. GFZ Data Services. https://doi.org/10.5880/pik.2023.001
- Fernandez-Palomino, C. A., Hattermann, F. F., Krysanova, V., Vega-Jácome, F., Menz, C., Gleixner, S., & Bronstert, A. (2024). High-resolution climate projection dataset based on CMIP6 for Peru and Ecuador: BASD-CMIP6-PE. *Scientific Data*, *11*(1), Article 34. https://doi.org/10.1038/s41597-023-02863-z

La librería `basdcmip6pe` se distribuye bajo la **Licencia MIT** ([LICENSE.md](LICENSE.md)).
