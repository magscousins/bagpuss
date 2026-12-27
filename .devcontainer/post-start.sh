#!/bin/sh
# This script is run every time the container starts.

# Restart the rserver with sudo otherwise it won't run for the rstudio user.
sudo rserver
sleep 2
sudo pkill rserver
