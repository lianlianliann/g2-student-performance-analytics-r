# Save and load CSV records and summarize grades overall and by program.
save_records_csv <- function(records, file_path = "data/student_records.csv") {
  dir.create(dirname(file_path), recursive = TRUE, showWarnings = FALSE)
  write.csv(records, file = file_path, row.names = FALSE, fileEncoding = "UTF-8")
  invisible(file_path)
}

load_records_csv <- function(file_path = "data/student_records.csv") {
  if (!file.exists(file_path)) stop("CSV file not found.")
  x <- read.csv(file_path, colClasses = "character", stringsAsFactors = FALSE,
                fileEncoding = "UTF-8", check.names = FALSE, na.strings = character())
  if (length(names(x)) != 10L || !setequal(names(x), STUDENT_RECORD_COLUMNS))
    stop("Expected the ten student columns.")
  if (nrow(x)) {
    x$StudentId <- vapply(x$StudentId, validate_student_id, integer(1))
    if (anyDuplicated(x$StudentId) || any(x$StudentId < 2026001L))
      stop("Duplicate or out-of-range ID.")
    x$FullName <- vapply(x$FullName, validate_non_empty_string, character(1))
    x$Program <- toupper(vapply(x$Program, validate_non_empty_string, character(1)))
    x$YearLevel <- vapply(x$YearLevel, validate_year_level, integer(1))
    for (field in c("MidtermGrade", "FinalExamGrade", "AttendanceRate")) {
      x[[field]] <- vapply(x[[field]], validate_score_range, numeric(1), field_name = field)
    }
    # Rebuild derived fields so edited CSV values cannot override the grade rule.
    x$FinalAverage <- compute_final_average(x$MidtermGrade, x$FinalExamGrade)
    x$Remarks <- compute_remarks(x$FinalAverage)
    dates <- as.Date(x$DateRecorded, format = "%Y-%m-%d")
    if (anyNA(dates) || any(as.character(dates) != x$DateRecorded)) stop("Invalid date.")
    x$DateRecorded <- dates
  }
  df <- enforce_schema_types(x)
  list(records = df, last_issued_id = max(c(2026000L, df$StudentId)))
}

csv_path <- function(default_path) {
  path <- trimws(read_console_input(sprintf("CSV path [Enter for %s]: ", default_path)))
  if (nzchar(path)) path else default_path
}

prompt_save_csv <- function(records, default_path = "data/student_records.csv") {
  path <- csv_path(default_path)
  if (file.exists(path) && !identical(toupper(trimws(read_console_input("Overwrite? Y/N: "))), "Y"))
    return(cat("Save cancelled.\n"))
  tryCatch({
    save_records_csv(records, path)
    cat("Saved to", path, "| Rows:", nrow(records), "\n")
  }, error = function(e) cat("Save failed:", conditionMessage(e), "\n"))
}

prompt_load_csv <- function(current_records, current_last_id, default_path = "data/student_records.csv") {
  path <- csv_path(default_path)
  original <- list(records = current_records, last_issued_id = current_last_id)
  if (nrow(current_records) &&
      !identical(toupper(trimws(read_console_input("Replace current records? Y/N: "))), "Y"))
    return(original)
  tryCatch({
    result <- load_records_csv(path)
    result$last_issued_id <- max(result$last_issued_id, current_last_id)
    cat("Loaded", nrow(result$records), "records from", path, "\n")
    result
  }, error = function(e) {
    cat("Current records retained:", conditionMessage(e), "\n")
    original
  })
}

# The same calculations apply to a whole table or a table grouped by Program.
compute_overall_statistics <- function(records) {
  dplyr::summarise(records,
                   TotalStudents = dplyr::n(),
                   MeanFinalAverage = if (dplyr::n()) mean(FinalAverage) else NA_real_,
                   MedianFinalAverage = median(FinalAverage),
                   SDFinalAverage = sd(FinalAverage),
                   HighestFinalAverage = if (dplyr::n()) max(FinalAverage) else NA_real_,
                   LowestFinalAverage = if (dplyr::n()) min(FinalAverage) else NA_real_,
                   PassedCount = sum(Remarks == "Passed"),
                   FailedCount = sum(Remarks == "Failed"),
                   PassingRatePct = if (dplyr::n()) 100 * mean(Remarks == "Passed") else NA_real_,
                   .groups = "drop")
}

compute_program_statistics <- function(records) {
  compute_overall_statistics(dplyr::group_by(records, .data$Program))
}

display_statistical_summary <- function(records) {
  if (!nrow(records)) return(cat("No records to summarize.\n"))
  show_table <- function(x) {
    x <- as.data.frame(x)
    nums <- vapply(x, is.numeric, logical(1))
    x[nums] <- lapply(x[nums], round, digits = 2)
    print(x, row.names = FALSE)
  }
  cat("\nOverall summary\n")
  show_table(compute_overall_statistics(records))
  cat("\nPer-program summary (SD is NA for one student)\n")
  show_table(compute_program_statistics(records))
}
