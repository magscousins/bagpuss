# Reproducible Working Environments

## Codespace

Create a Codespace for this repository from GitHub
and wait for the
environment to finish building.

![Codespace](assets/images/codespace.png "Codespace")

It uses the repository's devcontainer configuration,
which installs the project dependencies and configures R,
Radian, and the VS Code extensions.

## Devcontainer

To use the same environment locally,
install Docker and the VS Code Dev Containers extension.
Clone this repository, open it in VS Code and
choose **Reopen in Container** when prompted
(or run **Dev Containers: Reopen in Container** from the Command Palette).
Wait for the container setup to finish,
it restores the R project library with `renv`.

