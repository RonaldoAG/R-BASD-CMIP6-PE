# ------------------------------------------------------------------------------
# Proyecto : BASD-CMIP6-PE (paquete R: basdcmip6pe)
# Autores  : Ronaldo Anticona Guillen (ronaldoag1007@gmail.com)
#            Harold Llauca Soto (hllauca@gmail.com)
# Ejemplo 1: Consulta del catálogo remoto y planificación temporal multi-período
# ------------------------------------------------------------------------------

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

# 1. Consulta del catálogo remoto sin descarga de archivos
cat_info <- basd_catalog(
  models    = "GFDL-ESM4",
  scenarios = c("historical", "ssp126"),
  variables = "pr",
  period    = c(2020, 2030)
)

print(cat_info)
summary(cat_info)
print(head(as.data.frame(cat_info)))

# 2. Planificación para período histórico de referencia (1981-2010) y futuro (2021-2050)
out_dir <- file.path(tempdir(), "basd_ejemplo_01")

plan_climatico <- basd_plan(
  models    = c("GFDL-ESM4", "MPI-ESM1-2-HR"),
  scenarios = c("historical", "ssp370"),
  variables = c("pr", "tas", "tasmax", "tasmin"),
  periods   = list(c(1981, 2010), c(2021, 2050)),
  location  = out_dir
)

print(plan_climatico)
summary(plan_climatico)
