test_that("find_project_root finds a DESCRIPTION file", {
  # ARRANGE
  project <- tempfile("project-")
  nested <- file.path(project, "nested")
  dir.create(nested, recursive = TRUE)
  writeLines("Package: another_project", file.path(project, "DESCRIPTION"))
  on.exit(unlink(project, recursive = TRUE), add = TRUE)

  # ACT
  result <- find_project_root(nested)

  # ASSERT
  expect_identical(result, normalizePath(project))
})

test_that("find_project_root errors when no DESCRIPTION file is found", {
  # ARRANGE
  start <- tempfile("no-project-")
  dir.create(start)
  on.exit(unlink(start, recursive = TRUE), add = TRUE)

  # ACT
  result <- tryCatch(find_project_root(start), error = identity)

  # ASSERT
  expect_s3_class(result, "error")
  expect_match(conditionMessage(result), "Could not find the project root.")
})
