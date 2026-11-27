# ------------------------------------------------------------------------------
# Proyecto : BASD-CMIP6-PE (paquete R: basdcmip6pe)
# Autores  : Ronaldo Anticona Guillen (ronaldoag1007@gmail.com)
#            Harold Llauca Soto (hllauca@gmail.com)
# Ejemplo 3: Recorte espacial por cuenca hidrográfica (.shp y objeto sf)
# ------------------------------------------------------------------------------

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")
stopifnot(nzchar(shp_piura), file.exists(shp_piura))

out_dir <- file.path(tempdir(), "basd_ejemplo_03")

# 1. Planificación mediante ruta a archivo Shapefile
plan_cuenca <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = c("pr", "tas"),
  period      = c(2020, 2025),
  vector_file = shp_piura,
  location    = out_dir
)
print(plan_cuenca)

# 2. Planificación mediante geometría sf en memoria
cuenca_sf <- sf::st_read(shp_piura, quiet = TRUE)
plan_cuenca_sf <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = "pr",
  period      = c(2020, 2025),
  vector_file = cuenca_sf,
  location    = out_dir
)
print(plan_cuenca_sf)

# Ejecución opcional de la descarga y recorte por polígono:
# res_cuenca <- basd_download(plan_cuenca, keep_raw = FALSE)
