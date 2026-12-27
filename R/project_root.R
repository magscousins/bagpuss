#' Find the project root
#'
#' Walk up from a directory until finding a DESCRIPTION file.
#'
#' @param start Directory from which to begin searching.
#' @return The normalized path to the project root.
#' @export
find_project_root <- function(start = getwd()) {
  if (!dir.exists(start)) {
    stop("`start` must be an existing directory.", call. = FALSE)
  }

  current <- normalizePath(start, mustWork = TRUE)
  repeat {
    description <- file.path(current, "DESCRIPTION")
    if (file.exists(description)) {
      return(current)
    }

    parent <- dirname(current)
    if (identical(parent, current)) {
      stop("Could not find the project root.", call. = FALSE)
    }
    current <- parent
  }
}
