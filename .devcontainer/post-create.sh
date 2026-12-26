#!/bin/sh
# This script is run after the container is created.

# Restore the project library so .Rprofile can load the package.
Rscript -e 'renv::restore(prompt = FALSE)'

# Set up the language server for vscode to use.
Rscript -e 'install.packages("languageserver")'

# The Radian terminal is a bit neater so we will have that as well.
uv tool install radian
