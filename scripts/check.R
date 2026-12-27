pkgload::load_all()
paths <- c("R", "scripts", "tests")

for (path in paths) {
  styler::style_dir(path)
}

# Styler handles indentation; avoid conflicting indentation lint rules.
linters <- lintr::linters_with_defaults(indentation_linter = NULL)
lints <- unlist(
  lapply(paths, lintr::lint_dir, linters = linters),
  recursive = FALSE
)

if (length(lints)) {
  print(lints)
  stop("lintr found issues.", call. = FALSE)
}
