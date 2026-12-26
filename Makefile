# Consistent set of make tasks.
.DEFAULT_GOAL:=help  # because it's is a safe task.

.PHONY: help
help: # Show help for each of the makefile recipes.
	@grep -E '^[a-zA-Z0-9 -]+:.*#'  Makefile | sort | while read -r l; do printf "\033[1;32m$$(echo $$l | cut -f 1 -d':')\033[00m:$$(echo $$l | cut -f 2- -d'#')\n"; done

lock:  # Install the packages in the DESCRIPTION and snapshot for the renv.lock
	R -e "renv::install(); renv::snapshot();"

publish: # Build the documentation for publishing.
	uvx --from zensical zensical build

.PHONY: r # because there is a directory called r.
r:  # Run Rstudio server
	@echo "https://127.0.0.1:8787/"
	sudo su - rstudio -c 'rserver'

.PHONY: renv # because there is a directory called renv.
renv:  # Setup the renv.
	R -e "install.packages('renv'); renv::restore();"

test: renv # Run the R tests.
	R -e "devtools::test()"

all:  Do everything
	Rscript R/run_t_tests.R
