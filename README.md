# basdcmip6pe: Bias-Adjusted CMIP6 Daily Climate Data Downloader for Peru & Ecuador

<!-- NOTA DE PUBLICACIÓN: Reemplazar 'USUARIO' por tu nombre de usuario real de GitHub antes o después de publicar el repositorio -->
[![R-CMD-check](https://github.com/USUARIO/BASD-CMIP6-PE-GITHUB/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/USUARIO/BASD-CMIP6-PE-GITHUB/actions/workflows/R-CMD-check.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**`basdcmip6pe`** es un paquete científico en R orientado a objetos (S3) diseñado para el descubrimiento programático, la planificación temporal, la descarga masiva con caché y el recorte espacial estandarizado (**CF-1.7**) de las proyecciones climáticas diarias ajustadas por sesgo y reducidas de escala para el Perú y Ecuador (**BASD-CMIP6-PE**; PIK Potsdam, DOI: [10.5880/PIK.2023.001](https://doi.org/10.5880/PIK.2023.001)).

---

## 🎯 Objetivos y Alcance

 Facilitar a investigadores, hidrólogos, climatólogos y tomadores de decisiones en el Perú y Ecuador un flujo de trabajo reproducible y libre de fricciones técnicas para acceder y procesar proyecciones diarias CMIP6 de alta resolución.

- **Ámbito Geográfico**: Perú y Ecuador (`19°S` a `2°N` y `82°W` a `67°W`).
- **Resolución Espacial**: `0.1°` (~10 km por celda).
- **Resolución Temporal**: Diaria (`historical`: 1850–2014; `ssp126`, `ssp370`, `ssp585`: 2015–2100).
- **Sistema Geodésico de Referencia**: Estrictamente **`EPSG:4326` (WGS84)**, con reproyección automática de capas vectoriales de entrada.
- **Variables y Unidades Estandarizadas (UDUNITS-2)**:
  - `pr`: Precipitación diaria total (`mm`, `lwe_thickness_of_precipitation_amount`).
  - `tas`: Temperatura media diaria del aire cerca de la superficie (`degC`, `air_temperature`).
  - `tasmax`: Temperatura máxima diaria del aire (`degC`, `air_temperature`).
  - `tasmin`: Temperatura mínima diaria del aire (`degC`, `air_temperature`).

---

## 🧩 Problema que Resuelve

Trabajar directamente con los archivos crudos del repositorio BASD-CMIP6-PE presenta cuatro retos recurrentes en proyectos hidrológicos y climáticos:

1. **Fragmentación temporal en el servidor**: Las series diarias están divididas en bloques decenales heterogéneos (`1981_1990`, `2015_2020`, `2021_2030`, etc.) organizados en árboles profundos de directorios por escenario y GCM.
2. **Incompatibilidad de codificación en R >= 4.2 (Windows/UTF-8)**: Los archivos NetCDF originales incluyen etiquetas de unidades con caracteres en codificación Latin-1 (ej. `\xb0C`), lo que provoca el error crítico `invalid multibyte string` al exportar subconjuntos espaciales mediante `terra::writeCDF()` y `ncdf4`.
3. **Ausencia de servicios OPeNDAP/Zarr**: El acceso remoto parcial (`/vsicurl/`) sobre NetCDF4 comprimidos requiere miles de peticiones HTTP Range por serie temporal, degradando severamente el rendimiento.
4. **Descargas redundantes y alto consumo de almacenamiento**: Descargar dominios regionales completos (~220 MB por bloque decenal) sin verificación de integridad ni recorte automático dificulta la reproducibilidad.

`basdcmip6pe` abstrae todos estos desafíos mediante un pipeline S3 desacoplado y un motor formal de normalización **CF-1.7**.

---

## ✨ Características Principales

- **Descubrimiento dinámico (`basd_catalog`)**: Inspecciona los índices HTML de PIK Potsdam en tiempo real sin descargar datos.
- **Planificación desacoplada (`basd_plan`)**: Resuelve traslapes matemáticos de intervalos (`year`, `period`, `periods`), valida coordenadas dentro del dominio y estima tamaño total y tiempo de descarga antes de transferir bytes.
- **Caché inteligente HTTP HEAD (`basd_download`)**: Compara el tamaño local en disco con el `Content-Length` remoto para omitir archivos íntegros y reanudar descargas incompletas; permite eliminar archivos globales tras el recorte (`keep_raw = FALSE`).
- **Motor espacial universal**: Soporta coordenadas únicas (`lon`/`lat`), redes de estaciones (`data.frame`, `matrix`, `list`) con máscara opcional `mask_points = TRUE`, Shapefiles (`.shp`), GeoPackages (`.gpkg`) y objetos `sf` o `SpatVector` en memoria.
- **Estandarización científica CF-1.7 (`basd_crop` y `basd_download`)**: Limpia metadatos heredados no portables e inyecta unidades ASCII UDUNITS-2 (`mm`, `degC`), `standard_name`, `long_name`, `cell_methods` y trazabilidad ISO 8601 en `history`, garantizando compatibilidad inmediata con **R** (`terra`, `stars`), **Python** (`xarray`, `cf_xarray`), **CDO**, **NCO**, **QGIS**, **ArcGIS** y **Panoply**.

```mermaid
flowchart LR
    A["1. Descubrimiento\nbasd_catalog()"] --> B["2. Planificación\nbasd_plan()"]
    B --> C["3. Descarga + Caché HEAD\nbasd_download()"]
    C --> D["4. Motor Espacial + CF-1.7\nterra / sf / ncdf4"]
    E["NetCDF Local"] --> F["Recorte Independiente\nbasd_crop()"]
    F --> D
    D --> G["NetCDF CF-1.7\nInteroperable"]
```

---

## 📦 Instalación y Dependencias

### Instalación desde GitHub

```r
if (!requireNamespace("devtools", quietly = TRUE)) {
  install.packages("devtools")
}

# Reemplazar USUARIO por la cuenta oficial de GitHub donde se aloje el repositorio:
devtools::install_github("USUARIO/BASD-CMIP6-PE-GITHUB")
```

Para instalar también la viñeta integrada durante la descarga:

```r
devtools::install_github("USUARIO/BASD-CMIP6-PE-GITHUB", build_vignettes = TRUE)
```

### Instalación desde copia local del repositorio

```r
devtools::install("ruta/a/BASD-CMIP6-PE-GITHUB")
```

### Dependencias

- **R**: `>= 4.2.0`
- **Paquetes R (`Imports`)**: `terra`, `sf`, `ncdf4`, `httr`, `rvest`, `tictoc` (además de paquetes base `stats`, `tools`, `utils`).
- **Requisitos del sistema (Linux / macOS)**: Bibliotecas geoespaciales estándar para `terra`, `sf` y `ncdf4` (`GDAL`, `GEOS`, `PROJ`, `NetCDF`, `UDUNITS-2`). En Windows, los binarios de CRAN ya incluyen estas librerías.

---

## 🚀 Ejemplos Básicos de Utilización

### 1. Explorar catálogo remoto y planificar períodos múltiples

```r
library(basdcmip6pe)

# Consultar archivos disponibles sin descargar
cat_info <- basd_catalog(
  models    = "GFDL-ESM4",
  scenarios = "ssp126",
  variables = "pr",
  period    = c(2020, 2030)
)
print(cat_info)

# Planificar comparación entre período histórico (1981-2010) y futuro (2021-2050)
plan_clima <- basd_plan(
  models    = c("GFDL-ESM4", "MPI-ESM1-2-HR"),
  scenarios = c("historical", "ssp370"),
  variables = c("pr", "tas"),
  periods   = list(c(1981, 2010), c(2021, 2050)),
  location  = "downloads_clima"
)
print(plan_clima)
summary(plan_clima)
```

### 2. Extracción en coordenada única y en múltiples estaciones

```r
# Coordenada puntual única (Piura: lon = -80.63, lat = -5.19)
plan_punto <- basd_plan(
  models    = "GFDL-ESM4",
  scenarios = "ssp370",
  variables = c("pr", "tas"),
  lon       = -80.63,
  lat       = -5.19,
  period    = c(2020, 2025),
  location  = "downloads_punto"
)
res_punto <- basd_download(plan_punto, keep_raw = FALSE)

# Red de estaciones con enmascaramiento NA de celdas intermedias
estaciones <- data.frame(
  estacion = c("Piura", "Lima", "Cusco"),
  lon      = c(-80.63, -77.04, -71.96),
  lat      = c(-5.19,  -12.04, -13.53)
)

plan_multi <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = "pr",
  point       = estaciones,
  period      = c(2020, 2025),
  mask_points = TRUE,
  location    = "downloads_estaciones"
)
res_multi <- basd_download(plan_multi)
```

### 3. Recorte por cuenca hidrográfica (reproducible con datos incluidos)

El paquete incluye el shapefile de la cuenca Piura y un archivo NetCDF de muestra en `inst/extdata/` para probar el flujo inmediatamente tras una instalación limpia:

```r
library(basdcmip6pe)

# Ruta al shapefile de la cuenca Piura incluido en el paquete
shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")

plan_cuenca <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = "pr",
  period      = c(2020, 2025),
  vector_file = shp_piura,
  location    = file.path(tempdir(), "downloads_cuenca")
)
print(plan_cuenca)
# res_cuenca <- basd_download(plan_cuenca, keep_raw = FALSE)

# Prueba local inmediata (100% offline) con basd_crop()
sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
out_nc <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = file.path(tempdir(), "piura_cf17.nc")
)
terra::rast(out_nc)
```

---

## 🧩 Descripción de Módulos y Funciones

### API Pública Exportada

| Función / Método | Descripción |
|---|---|
| `basd_catalog()` | Consulta dinámica del catálogo remoto en PIK Potsdam y devuelve un objeto `basd_catalog`. |
| `basd_plan()` | Construye un plan de ejecución `basd_plan` validando períodos, dominio espacial y volumen estimado. |
| `basd_download()` | Ejecuta un `basd_plan` gestionando descargas HTTP, caché `HEAD`, recorte espacial y estandarización CF-1.7. |
| `basd_crop()` | Recorta y normaliza a CF-1.7 cualquier archivo NetCDF BASD-CMIP6-PE local hacia un punto, multipunto o polígono. |
| `print()`, `summary()`, `as.data.frame()` | Métodos S3 para inspección ejecutiva, tablas cruzadas `[Modelo x Escenario]` y coerción tabular. |

### Arquitectura Interna (`R/internal_*.R`)

- `internal_config.R`: Dominio geográfico, constantes HTTP y registro maestro de metadatos CF-1.7 / UDUNITS-2.
- `internal_validation.R` y `internal_temporal.R`: Validación defensiva de entradas y resolución de intersección de intervalos temporales.
- `internal_http.R`, `internal_parser.R`, `internal_urls.R`, `internal_filenames.R`, `internal_cache.R`: Capa desacoplada de red, scraping de índices Apache, reintentos con `stop_for_status()` y verificación de caché.
- `internal_spatial.R` e `internal_normalize.R`: Motor geoespacial (`terra`/`sf`) y motor de normalización/auditoría NetCDF CF-1.7 (`ncdf4`).

---

## 📂 Estructura del Repositorio

```text
BASD-CMIP6-PE-GITHUB/
├── DESCRIPTION                  # Metadatos del paquete R (Package: basdcmip6pe)
├── NAMESPACE                    # Exportaciones e importaciones generadas por roxygen2
├── LICENSE / LICENSE.md         # Licencia MIT
├── README.md                    # Documentación general del proyecto
├── NEWS.md                      # Registro de cambios por versión
├── CONTRIBUTING.md              # Guía para colaboradores
├── CODE_OF_CONDUCT.md           # Código de conducta
├── CITATION.cff                 # Metadatos estándar de citación para GitHub
├── BASD-CMIP6-PE.Rproj          # Proyecto de RStudio
├── R/                           # Código fuente modular de todas las funciones
├── man/                         # Documentación técnica (.Rd) de las funciones
├── tests/testthat/              # Suite de pruebas unitarias e integración automatizadas
├── vignettes/                   # Viñeta oficial (getting-started.Rmd)
├── inst/
│   ├── CITATION                 # Citación formal mediante citation("basdcmip6pe")
│   └── extdata/                 # Shapefile de cuenca Piura y NetCDF CF-1.7 de muestra
├── examples/                    # Ejemplos modulares reproducibles (01 a 04)
├── docs/                        # Reporte guía técnico en Quarto (.qmd) y PDF de referencia
├── scripts/                     # Script de demostración integral extremo a extremo
└── .github/workflows/           # Integración continua multiplataforma (R-CMD-check.yaml)
```

---

## 📚 Referencias Científicas y Técnicas

- **Dataset BASD-CMIP6-PE**: Fernandez-Palomino, C. A., Hattermann, F. F., Krysanova, V., Lange, S., Rietbroek, R., Lavado-Casimiro, W., Huerta, A., & Rau, P. (2023). *BASD-CMIP6-PE: Bias-Adjusted and Statistically Downscaled CMIP6 Projections over Peru and Ecuador*. GFZ Data Services / PIK Potsdam. <https://doi.org/10.5880/PIK.2023.001>
- **Publicación asociada**: Fernandez-Palomino, C. A., Hattermann, F. F., Krysanova, V., Vega-Jácome, F., Menz, C., Gleixner, S., Bronstert, A., Lavado-Casimiro, W., & Santini, W. (2024). *High-resolution climate projection dataset based on CMIP6 for Peru and Ecuador: BASD-CMIP6-PE*. Scientific Data, 11, 34. <https://doi.org/10.1038/s41597-023-02863-z>
- **Metodología ISIMIP3BASD**: Lange, S. (2019). *Trend-preserving bias adjustment and statistical downscaling with ISIMIP3BASD (v1.0)*. Geoscientific Model Development, 12(7), 3055–3070. <https://doi.org/10.5194/gmd-12-3055-2019>
- **Estándar CF-Conventions**: Eaton, B., et al. *NetCDF Climate and Forecast (CF) Metadata Conventions v1.7*. <https://cfconventions.org/>

---

## 📖 Citación y Contacto

Para citar el paquete en trabajos científicos, ejecute en R:

```r
citation("basdcmip6pe")
```

- **Autor y Mantenedor**: Ronaldo Anticona Guillen (<ronaldoag1007@gmail.com>)
- **Reporte de errores y sugerencias**: [GitHub Issues](https://github.com/USUARIO/BASD-CMIP6-PE-GITHUB/issues) *(actualizar `USUARIO` al publicar)*.

---

## 📄 Licencia

Distribuido bajo la **Licencia MIT**. Consulte [LICENSE.md](LICENSE.md) y [LICENSE](LICENSE) para más detalles.
