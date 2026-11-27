# ------------------------------------------------------------------------------
# Proyecto : BASD-CMIP6-PE (paquete R: basdcmip6pe)
# Autores  : Ronaldo Anticona Guillen (ronaldoag1007@gmail.com)
#            Harold Llauca Soto (hllauca@gmail.com)
# Ejemplo 2: Planificación para coordenada única y red de estaciones
# ------------------------------------------------------------------------------

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

out_dir <- file.path(tempdir(), "basd_ejemplo_02")

# A. Estación individual en coordenadas geográficas WGS84 (EPSG:4326)
plan_piura <- basd_plan(
  models    = "GFDL-ESM4",
  scenarios = "ssp370",
  variables = c("pr", "tas"),
  lon       = -80.63,
  lat       = -5.19,
  period    = c(2020, 2025),
  location  = out_dir
)
print(plan_piura)

# B. Red de estaciones con enmascaramiento NA de celdas no coincidentes
estaciones <- data.frame(
  estacion = c("Piura", "Lima", "Cusco"),
  lon      = c(-80.63, -77.04, -71.96),
  lat      = c(-5.19,  -12.04, -13.53)
)

plan_estaciones <- basd_plan(
  models      = "GFDL-ESM4",
  scenarios   = "ssp370",
  variables   = c("pr", "tas"),
  point       = estaciones,
  period      = c(2020, 2025),
  mask_points = TRUE,
  location    = out_dir
)
print(plan_estaciones)

# Ejecución opcional de la transferencia y recorte:
# res_piura      <- basd_download(plan_piura, keep_raw = FALSE)
# res_estaciones <- basd_download(plan_estaciones, keep_raw = FALSE)
