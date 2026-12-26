# Get a Rocker image (without LaTeX).
FROM ghcr.io/rocker-org/devcontainer/tidyverse:4.6

# Install uv and uvx for everyone not just the current user.
# Often UV is installed using parts copied from the UV docker image, but this
# approach is more reliable for different base images.
RUN curl -LsSf https://astral.sh/uv/install.sh | sh \
    && cp /root/.local/bin/uv /usr/local/bin/uv \
    && cp /root/.local/bin/uvx /usr/local/bin/uvx \

# Install LaTeX and packages to support the R packages.
RUN apt-get --quiet update \
    && apt-get install --assume-yes texlive-latex-extra texlive-extra-utils latexmk \
    && apt-get install --assume-yes libgdal-dev libgeos-dev libproj-dev libtbb-dev libuv1 gdal-bin \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# # Pre populate the renv cache with the packages we need.
# ENV RENV_PATHS_CACHE=/opt/renv/cache
# COPY renv.lock renv.lock
# RUN R -e "install.packages('renv'); renv::restore()"

# Add labels for GitHub packages.
LABEL org.opencontainers.image.source=https://github.com/magscousins/bagpuss
LABEL org.opencontainers.image.title="Statistics"
LABEL org.opencontainers.image.description="Statistics with R."
LABEL org.opencontainers.image.version="0.0.1"
LABEL org.opencontainers.image.authors="Mags Cousins <magscousins@hotmail.com>"
