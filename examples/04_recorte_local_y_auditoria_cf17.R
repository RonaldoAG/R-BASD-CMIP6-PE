# ==============================================================================
# EJEMPLO 04: Recorte Local Reproducible Offline (basd_crop) y Auditoría CF-1.7
# Paquete: basdcmip6pe (v0.2.0)
# Nota: Este ejemplo se ejecuta 100% offline usando los datos de inst/extdata/.
# ==============================================================================

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
stopifnot(nzchar(sample_nc), file.exists(sample_nc))

out_nc <- file.path(tempdir(), "piura_cf17_verificado.nc")

# Ejecutar recorte espacial y estandarización CF-1.7 sobre archivo local
archivo_salida <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = out_nc,
  overwrite   = TRUE
)

cat("\nArchivo generado:", archivo_salida, "\n\n")

# Inspección espacial con terra
r_out <- terra::rast(archivo_salida)
print(r_out)

# Auditoría detallada de atributos CF-1.7 con ncdf4
nc <- ncdf4::nc_open(archivo_salida)
cat("\n--- ATRIBUTOS GLOBALES CF-1.7 ---\n")
for (att in c("Conventions", "title", "institution", "project", "references", "source", "history")) {
  cat(sprintf(" * %-12s : %s\n", att, ncdf4::ncatt_get(nc, 0, att)$value))
}

cat("\n--- ATRIBUTOS DE VARIABLE ---\n")
for (vname in names(nc$var)) {
  cat(sprintf(" Variable [%s]:\n", vname))
  cat(sprintf("   - units         : %s\n", ncdf4::ncatt_get(nc, vname, "units")$value))
  cat(sprintf("   - standard_name : %s\n", ncdf4::ncatt_get(nc, vname, "standard_name")$value))
  cat(sprintf("   - long_name     : %s\n", ncdf4::ncatt_get(nc, vname, "long_name")$value))
  cat(sprintf("   - cell_methods  : %s\n", ncdf4::ncatt_get(nc, vname, "cell_methods")$value))
}
ncdf4::nc_close(nc)
