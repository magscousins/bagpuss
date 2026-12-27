#!/usr/bin/env Rscript

pkgload::load_all(quiet = TRUE)

data_path <- file.path(
  bagpuss::config$data$external,
  "year=2014",
  "myxas_glutinosa_at_lake_tegid.csv"
)

if (!file.exists(data_path)) {
  stop("Data file not found: ", data_path)
}

survey_data <- read.csv(data_path, check.names = FALSE)
date_column <- "Survey date"
total_column <- "Total Myxas individuals"
sample_columns <- grep(
  "^Sample location [0-9]+$",
  names(survey_data),
  value = TRUE
)
target_dates <- c("Aug-00", "Oct-14")
# These surveys are in different months, so seasonal effects cannot be
# separated from change over time using this two-date comparison.

if (!all(c(date_column, total_column) %in% names(survey_data))) {
  stop("Data file is missing required date or total columns.")
}
if (!length(sample_columns)) {
  stop("Data file has no sample location columns.")
}

target_matches <- vapply(
  target_dates,
  function(date) sum(survey_data[[date_column]] == date, na.rm = TRUE),
  integer(1)
)
if (any(target_matches != 1)) {
  stop("Expected exactly one survey row for each target date.")
}
selected_rows <- match(target_dates, survey_data[[date_column]])
if (!all(vapply(survey_data[sample_columns], is.numeric, logical(1))) ||
  !is.numeric(survey_data[[total_column]])) {
  stop("Sample counts and total counts must be numeric.")
}

counts <- as.matrix(
  survey_data[selected_rows, sample_columns, drop = FALSE]
)
if (anyNA(counts) || any(!is.finite(counts)) || any(counts < 0)) {
  stop("Selected sample counts must be finite, non-missing, and non-negative.")
}

observed_totals <- rowSums(counts)
reported_totals <- survey_data[[total_column]][selected_rows]
if (!identical(as.numeric(observed_totals), as.numeric(reported_totals))) {
  stop("Sample location counts do not match the reported totals.")
}

# The locations are repeated observations, so compare each location with
# itself rather than treating the two survey totals as independent samples.
earlier_counts <- counts[1, ]
later_counts <- counts[2, ]
# The signed-rank test compares paired changes across locations. Ties and
# zero changes mean the p-value is approximate, not an exact calculation.
test_result <- wilcox.test(
  later_counts,
  earlier_counts,
  paired = TRUE,
  exact = FALSE
)
alpha <- 0.05

cat("Paired Wilcoxon signed-rank test by sample location\n")
cat(sprintf(
  "%s total: %s\n%s total: %s\n",
  target_dates[1],
  observed_totals[1],
  target_dates[2],
  observed_totals[2]
))
cat(sprintf(
  "Mean paired change (%s minus %s): %.2f individuals per location\n",
  target_dates[2],
  target_dates[1],
  mean(later_counts - earlier_counts)
))
cat(sprintf(
  "Two-sided approximate p-value: %.4f\n",
  test_result$p.value
))
if (test_result$p.value < alpha) {
  cat("Conclusion: significant change at the 0.05 level.\n")
} else {
  cat("Conclusion: no significant change at the 0.05 level.\n")
}
