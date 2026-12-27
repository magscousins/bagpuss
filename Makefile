# Consistent set of make tasks.
.DEFAULT_GOAL:=help  # because it's is a safe task.

check: # Format, lint, and test R code.
	Rscript scripts/check.R

.PHONY: help
help: # Show help for each of the makefile recipes.
	@grep -E '^[a-zA-Z0-9 -]+:.*#'  Makefile | sort | while read -r l; do printf "\033[1;32m$$(echo $$l | cut -f 1 -d':')\033[00m:$$(echo $$l | cut -f 2- -d'#')\n"; done

lock:  # Install packages, generate package documentation, and snapshot renv.lock
	R -e "renv::install(); roxygen2::roxygenise(); renv::snapshot();"

publish: # Build the documentation for publishing.
	uvx --from zensical zensical build

.PHONY: r # because there is a directory called r.
r:  # Run Rstudio server
	@echo "http://localhost:8787/"
	sudo rserver --server-daemonize=0

test: # Run the R tests.
	Rscript scripts/test.R

dummy: # Run the dummy function.
	Rscript scripts/dummy_run.R
