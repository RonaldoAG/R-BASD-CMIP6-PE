# ==============================================================================
# DEMOSTRACIÓN INTEGRAL DE BASD-CMIP6-PE (basdcmip6pe v0.2.0)
# Dominio: Perú y Ecuador (19°S–2°N, 82°W–67°W, Res: 0.1°, Diaria, EPSG:4326)
# Unidades UDUNITS-2: Precipitación (mm), Temperatura (degC) | Estándar: CF-1.7
# ==============================================================================

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else if (requireNamespace("devtools", quietly = TRUE)) {
  devtools::load_all(".")
} else {
  stop("Por favor instale 'basdcmip6pe' o 'devtools' antes de ejecutar esta demostración.")
}

cat("\n=======================================================\n")
cat(" ETAPA 1: Validación Offline de Datos Incluidos y CF-1.7\n")
cat("=======================================================\n")

sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")

cat("Shapefile de ejemplo :", shp_piura, "\n")
cat("NetCDF de ejemplo    :", sample_nc, "\n")

out_demo_nc <- file.path(tempdir(), "demo_piura_crop.nc")
res_crop <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = out_demo_nc,
  overwrite   = TRUE
)
cat("Recorte local CF-1.7 exitoso ->", res_crop, "\n")

cat("\n=======================================================\n")
cat(" ETAPA 2: Consulta del Catálogo y Planificación Remota\n")
cat("=======================================================\n")

# Verificar conectividad con PIK Potsdam antes de consultar el servidor en vivo
head_check <- tryCatch(
  httr::HEAD("https://www.pik-potsdam.de/data/doi/10.5880/PIK.2023.001/BASD-CMIP6-PE/daily/", httr::timeout(15)),
  error = function(e) NULL
)

if (!is.null(head_check) && httr::status_code(head_check) == 200) {
  cat_info <- basd_catalog(
    models    = "GFDL-ESM4",
    scenarios = "ssp126",
    variables = "pr",
    period    = c(2020, 2030)
  )
  print(cat_info)

  plan_cuenca <- basd_plan(
    models      = "GFDL-ESM4",
    scenarios   = "ssp370",
    variables   = c("pr", "tas"),
    period      = c(2020, 2025),
    vector_file = shp_piura,
    location    = file.path(tempdir(), "demo_descargas")
  )
  print(plan_cuenca)
  summary(plan_cuenca)

  cat("\nPara ejecutar la descarga física del plan, utilice:\n")
  cat("  resultado <- basd_download(plan_cuenca, keep_raw = FALSE)\n")
} else {
  cat("[AVISO] Sin conexión actual al servidor de PIK Potsdam; etapas remotas omitidas.\n")
}

cat("\n=======================================================\n")
cat(" DEMOSTRACIÓN INTEGRAL FINALIZADA CON ÉXITO\n")
cat("=======================================================\n")
