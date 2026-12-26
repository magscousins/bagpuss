Sys.setenv(RENV_CONFIG_CACHE_ENABLED = "TRUE")
Sys.setenv(RENV_PATHS_CACHE = "~/.cache/R/renv")
Sys.setenv(RENV_PATHS_LIBRARY = "renv/library")
source("renv/activate.R")

if (interactive()) {
    pkgload::load_all(".", quiet = TRUE)
}
