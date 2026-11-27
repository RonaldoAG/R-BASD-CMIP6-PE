# Dynamic URL Construction for Remote Server Exploration

# Construct Base URL for Scenario
basd_url_scenario <- function(scenario) {
  base <- basd_get_config("base_url")
  paste0(sub("/$", "", base), "/", scenario, "/")
}

# Construct Base URL for Model inside Scenario
basd_url_model <- function(scenario, model) {
  scen_url <- basd_url_scenario(scenario)
  paste0(scen_url, model, "/")
}

# Construct Full File URL
basd_url_file <- function(scenario, model, filename) {
  mod_url <- basd_url_model(scenario, model)
  paste0(mod_url, filename)
}
