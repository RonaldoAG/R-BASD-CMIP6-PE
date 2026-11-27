# ==============================================================================
# EJEMPLO 03: Recorte Espacial por Cuenca Hidrográfica (.shp / sf / SpatVector)
# Paquete: basdcmip6pe (v0.2.0)
# ==============================================================================

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

# Localizar el shapefile de la cuenca Piura incluido en el paquete
shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")
stopifnot(nzchar(shp_piura), file.exists(shp_piura))

out_dir <- file.path(tempdir(), "basd_ejemplo_03")

# 1. Planificación pasando directamente la ruta al archivo .shp
plan_cuenca <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = c("pr", "tas"),
  period      = c(2020, 2025),
  vector_file = shp_piura,
  location    = out_dir
)
print(plan_cuenca)

# 2. Planificación pasando un objeto sf en memoria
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

# Para ejecutar la descarga y recorte por cuenca, descomente:
# res_cuenca <- basd_download(plan_cuenca, keep_raw = TRUE)
