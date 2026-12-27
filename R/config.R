#' Project configuration
#'
#' Project-level paths used by analysis scripts.
#'
#' @format A list containing `data$raw` and `data$external` directories.
#' @export
config <- list(
  data = list(
    raw = file.path("data", "raw"),
    external = file.path("data", "external")
  )
)
