# Contributing to basdcmip6pe

Thank you for your interest in contributing to **`basdcmip6pe`**!

## Scientific & Domain Standards

All contributions must preserve the scientific and technical standards of the **BASD-CMIP6-PE** product and **CF-1.7** conventions:

- **Spatial Domain**: Peru & Ecuador (`19°S` to `2°N`, `82°W` to `67°W`).
- **Spatial Resolution**: `0.1°` (~10 km grid cells).
- **Coordinate Reference System**: Strictly `EPSG:4326` (WGS84).
- **Standardized Units (UDUNITS-2 ASCII)**: Precipitation (`pr`) in `mm`; Temperature (`tas`, `tasmax`, `tasmin`) in `degC`.
- **Reproducibility**: Never introduce machine-specific absolute paths. Use `tempdir()` in tests/examples and `system.file(..., package = "basdcmip6pe")` for bundled data.

## How to Contribute

1. **Report Bugs**: Open an issue at [GitHub Issues](https://github.com/USUARIO/BASD-CMIP6-PE-GITHUB/issues) *(replace `USUARIO` once published)* with a minimal reproducible example.
2. **Propose Enhancements**: Open an issue describing the scientific use case before implementing major API changes.
3. **Submit Pull Requests**:
   - Fork the repository and create a descriptive feature branch.
   - Document all functions and S3 methods using `roxygen2` (`devtools::document()`).
   - Add unit tests under `tests/testthat/` covering new functionality and edge cases.
   - Verify that `devtools::check()` completes with **0 errors, 0 warnings, and 0 notes** before opening a PR.
