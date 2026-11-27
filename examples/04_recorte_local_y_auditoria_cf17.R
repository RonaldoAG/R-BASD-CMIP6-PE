# ------------------------------------------------------------------------------
# Proyecto : BASD-CMIP6-PE (paquete R: basdcmip6pe)
# Autores  : Ronaldo Anticona Guillen (ronaldoag1007@gmail.com)
#            Harold Llauca Soto (hllauca@gmail.com)
# Ejemplo 4: Recorte local con basd_crop() y verificación de metadatos CF-1.7
# ------------------------------------------------------------------------------

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

sample_nc <- system.file("extdata", "sample_piura_pr.nc", package = "basdcmip6pe")
stopifnot(nzchar(sample_nc), file.exists(sample_nc))

out_nc <- file.path(tempdir(), "piura_cf17_verificado.nc")

archivo_salida <- basd_crop(
  ncdf_file   = sample_nc,
  lon         = -80.63,
  lat         = -5.19,
  output_file = out_nc,
  overwrite   = TRUE
)

cat("\nArchivo exportado:", archivo_salida, "\n\n")
print(terra::rast(archivo_salida))

nc <- ncdf4::nc_open(archivo_salida)
cat("\n--- ATRIBUTOS GLOBALES CF-1.7 ---\n")
for (att in c("Conventions", "title", "institution", "project", "references", "source", "history")) {
  cat(sprintf(" * %-12s : %s\n", att, ncdf4::ncatt_get(nc, 0, att)$value))
}

cat("\n--- ATRIBUTOS DE VARIABLE ---\n")
for (vname in intersect(names(nc$var), c("pr", "tas", "tasmax", "tasmin"))) {
  cat(sprintf(" Variable [%s]:\n", vname))
  cat(sprintf("   - units         : %s\n", ncdf4::ncatt_get(nc, vname, "units")$value))
  cat(sprintf("   - standard_name : %s\n", ncdf4::ncatt_get(nc, vname, "standard_name")$value))
  cat(sprintf("   - long_name     : %s\n", ncdf4::ncatt_get(nc, vname, "long_name")$value))
  cat(sprintf("   - cell_methods  : %s\n", ncdf4::ncatt_get(nc, vname, "cell_methods")$value))
}
ncdf4::nc_close(nc)
