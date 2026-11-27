# ------------------------------------------------------------------------------
# Proyecto : BASD-CMIP6-PE (paquete R: basdcmip6pe v0.2.0)
# Autores  : Ronaldo Anticona Guillen (ronaldoag1007@gmail.com)
#            Harold Llauca Soto (hllauca@gmail.com)
# Dominio  : Perú y Ecuador (19°S–2°N, 82°W–67°W, 0.1°, diario, EPSG:4326)
# Propósito: Secuencia demostrativa local y remota del flujo de trabajo S3
# ------------------------------------------------------------------------------

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else if (requireNamespace("devtools", quietly = TRUE)) {
  devtools::load_all(".")
} else {
  stop("Instale 'basdcmip6pe' o 'devtools' antes de ejecutar este script.")
}

cat("\n--- 1. Procesamiento local y estandarización CF-1.7 ---\n")

sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
shp_piura <- system.file("extdata", "shp", "piuravf_wgs.shp", package = "basdcmip6pe")

out_demo_nc <- file.path(tempdir(), "demo_piura_crop.nc")
res_crop <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = out_demo_nc,
  overwrite   = TRUE
)
cat("Archivo generado:", res_crop, "\n")

cat("\n--- 2. Consulta del catálogo remoto y planificación por cuenca ---\n")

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

  cat("\nPara iniciar la descarga y el recorte espacial ejecute:\n")
  cat("  resultado <- basd_download(plan_cuenca, keep_raw = FALSE)\n")
} else {
  cat("[AVISO] Servidor remoto no disponible; consulta en línea omitida.\n")
}
