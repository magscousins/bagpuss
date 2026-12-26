#!/bin/sh

# This script is run after the container is created.
Rscript -e 'install.packages("languageserver")'
