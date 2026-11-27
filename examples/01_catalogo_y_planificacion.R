# ==============================================================================
# EJEMPLO 01: Exploración del Catálogo Remoto y Planificación Temporal
# Paquete: basdcmip6pe (v0.2.0)
# ==============================================================================

if (requireNamespace("basdcmip6pe", quietly = TRUE)) {
  library(basdcmip6pe)
} else {
  devtools::load_all(".")
}

# 1. Consultar el catálogo remoto sin descargar archivos (requiere internet)
cat_info <- basd_catalog(
  models    = "GFDL-ESM4",
  scenarios = c("historical", "ssp126"),
  variables = "pr",
  period    = c(2020, 2030)
)

print(cat_info)
summary(cat_info)

# Convertir resultados a data.frame estándar
df_catalogo <- as.data.frame(cat_info)
print(head(df_catalogo))

# 2. Generar un plan multi-modelo y multi-período (línea base vs futuro)
out_dir <- file.path(tempdir(), "basd_ejemplo_01")

plan_climatico <- basd_plan(
  models    = c("GFDL-ESM4", "MPI-ESM1-2-HR"),
  scenarios = c("historical", "ssp370"),
  variables = c("pr", "tas", "tasmax", "tasmin"),
  periods   = list(
    c(1981, 2010),  # Período histórico de referencia
    c(2021, 2050)   # Proyección futura
  ),
  location  = out_dir
)

print(plan_climatico)
summary(plan_climatico)
