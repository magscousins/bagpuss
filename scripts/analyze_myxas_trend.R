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

if (!all(c(date_column, total_column) %in% names(survey_data))) {
  stop("Data file is missing required date or total columns.")
}
if (!length(sample_columns)) {
  stop("Data file has no sample location columns.")
}
if (nrow(survey_data) < 3) {
  stop("At least three survey years are required to assess a trend.")
}

survey_dates <- survey_data[[date_column]]
if (anyNA(survey_dates) ||
  any(!grepl("^[A-Za-z]{3}-[0-9]{2}$", survey_dates))) {
  stop("Survey dates must use the format 'Mon-YY'.")
}

two_digit_year <- as.integer(sub("^.*-", "", survey_dates))
survey_year <- ifelse(
  two_digit_year < 69,
  2000 + two_digit_year,
  1900 + two_digit_year
)
if (anyDuplicated(survey_year)) {
  stop("Expected no more than one survey row per year.")
}

if (!all(vapply(survey_data[sample_columns], is.numeric, logical(1))) ||
  !is.numeric(survey_data[[total_column]])) {
  stop("Sample counts and total counts must be numeric.")
}

counts <- as.matrix(survey_data[sample_columns])
if (anyNA(counts) || any(!is.finite(counts)) || any(counts < 0)) {
  stop("Sample counts must be finite, non-missing, and non-negative.")
}
if (any(counts != floor(counts))) {
  stop("Sample counts must be whole numbers.")
}

observed_totals <- rowSums(counts)
reported_totals <- survey_data[[total_column]]
if (!identical(as.numeric(observed_totals), as.numeric(reported_totals))) {
  stop("Sample location counts do not match the reported totals.")
}

# Each location is measured repeatedly. The location terms account for
# persistent differences in abundance among locations.
site_year_counts <- data.frame(
  year = rep(survey_year, times = length(sample_columns)),
  location = rep(sample_columns, each = nrow(survey_data)),
  count = as.vector(counts)
)
site_year_counts$location <- factor(site_year_counts$location)

# Quasi-Poisson allows the variance to exceed the mean, common for count data.
# This tests a shared linear trend and does not model temporal autocorrelation.
trend_model <- glm(
  count ~ year + location,
  family = quasipoisson(link = "log"),
  data = site_year_counts
)
model_summary <- summary(trend_model)
trend_row <- model_summary$coefficients["year", ]
degrees_freedom <- df.residual(trend_model)
critical_value <- qt(0.975, df = degrees_freedom)
lower_log_rate <- trend_row["Estimate"] -
  critical_value * trend_row["Std. Error"]
upper_log_rate <- trend_row["Estimate"] +
  critical_value * trend_row["Std. Error"]
rate_ratio <- exp(trend_row["Estimate"])
rate_ratio_interval <- exp(c(lower_log_rate, upper_log_rate))

annual_totals <- data.frame(
  year = survey_year,
  total = observed_totals
)
annual_totals <- annual_totals[order(annual_totals$year), ]

cat("Annual totals:\n")
print(annual_totals, row.names = FALSE)
cat("\nRepeated-location quasi-Poisson trend model\n")
cat(sprintf(
  "Estimated annual rate change: %.1f%%\n",
  (rate_ratio - 1) * 100
))
cat(sprintf(
  "95%% confidence interval for the rate ratio: %.3f to %.3f\n",
  rate_ratio_interval[1],
  rate_ratio_interval[2]
))
cat(sprintf("Two-sided p-value for trend: %.4f\n", trend_row["Pr(>|t|)"]))

alpha <- 0.05
if (trend_row["Pr(>|t|)"] < alpha) {
  direction <- if (trend_row["Estimate"] > 0) "increasing" else "decreasing"
  cat(sprintf(
    "Conclusion: evidence of a significant %s trend at alpha = %.2f.\n",
    direction,
    alpha
  ))
} else {
  cat(sprintf(
    paste(
      "Conclusion: no statistically significant linear trend detected",
      "at alpha = %.2f; this does not establish that abundance was constant.\n"
    ),
    alpha
  ))
}

cat(
  paste(
    "Caution: survey month varies among years, so seasonal effects may be",
    "confounded with the trend. The model also assumes a shared linear",
    "trend and does not account for temporal autocorrelation.\n"
  )
)
