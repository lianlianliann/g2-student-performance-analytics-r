# ==============================================================================
# File: R/01_data_model.R
# Owner: Member 1 - Lian Luigi Paredes (Branch: ParedesLian)
# Description: Defines the 10-column student_records data.frame schema (empty
#              on startup), auto-increment StudentId logic (starting at
#              2026001), weighted FinalAverage and Remarks formulas, type
#              enforcement, and reusable readline() validation helpers.
# ==============================================================================

STUDENT_RECORD_COLUMNS <- c(
  "StudentId",
  "FullName",
  "Program",
  "YearLevel",
  "MidtermGrade",
  "FinalExamGrade",
  "AttendanceRate",
  "FinalAverage",
  "Remarks",
  "DateRecorded"
)

# Empty 10-column data.frame (0 pre-defined records)
create_empty_student_records <- function() {
  data.frame(
    StudentId      = integer(0),
    FullName       = character(0),
    Program        = character(0),
    YearLevel      = integer(0),
    MidtermGrade   = numeric(0),
    FinalExamGrade = numeric(0),
    AttendanceRate = numeric(0),
    FinalAverage   = numeric(0),
    Remarks        = character(0),
    DateRecorded   = as.Date(character(0)),
    stringsAsFactors = FALSE
  )
}

# Auto-increment StudentId starting at 2026001
generate_next_student_id <- function(records, last_issued_id = 2026000L) {
  if (!is.data.frame(records)) {
    stop("`records` must be a data.frame.", call. = FALSE)
  }

  base_id <- suppressWarnings(as.integer(last_issued_id))
  if (length(base_id) != 1L || is.na(base_id) || base_id < 2026000L) {
    base_id <- 2026000L
  }

  max_in_records <- 2026000L
  if (nrow(records) > 0L && "StudentId" %in% names(records)) {
    ids <- suppressWarnings(as.integer(records$StudentId))
    ids <- ids[!is.na(ids)]
    if (length(ids) > 0L) {
      max_in_records <- max(ids)
    }
  }

  as.integer(max(max_in_records, base_id) + 1L)
}

# Weighted average: 40% Midterm + 60% Final Exam
compute_final_average <- function(midterm_grade, final_exam_grade) {
  mid <- suppressWarnings(as.numeric(midterm_grade))
  fin <- suppressWarnings(as.numeric(final_exam_grade))

  if (any(is.na(mid)) || any(!is.finite(mid)) || any(mid < 0) || any(mid > 100)) {
    stop("MidtermGrade must be numeric between 0.00 and 100.00.", call. = FALSE)
  }
  if (any(is.na(fin)) || any(!is.finite(fin)) || any(fin < 0) || any(fin > 100)) {
    stop("FinalExamGrade must be numeric between 0.00 and 100.00.", call. = FALSE)
  }

  round((mid * 0.40) + (fin * 0.60), 2)
}

# Passed if FinalAverage >= 75.00, else Failed
compute_remarks <- function(final_average) {
  avg <- suppressWarnings(as.numeric(final_average))
  if (any(is.na(avg)) || any(!is.finite(avg))) {
    stop("FinalAverage must be a finite numeric value.", call. = FALSE)
  }
  ifelse(avg >= 75.00, "Passed", "Failed")
}

# Enforce column names and exact R data types (also keeps CSV imports clean)
enforce_schema_types <- function(records) {
  if (!is.data.frame(records)) {
    stop("`records` must be a data.frame.", call. = FALSE)
  }

  missing_cols <- setdiff(STUDENT_RECORD_COLUMNS, names(records))
  if (length(missing_cols) > 0L) {
    stop(
      sprintf("Missing required column(s): %s", paste(missing_cols, collapse = ", ")),
      call. = FALSE
    )
  }

  if (nrow(records) == 0L) {
    return(create_empty_student_records())
  }

  parsed_dates <- if (inherits(records$DateRecorded, "Date")) {
    records$DateRecorded
  } else {
    as.Date(as.character(records$DateRecorded))
  }

  if (any(is.na(parsed_dates))) {
    stop("Invalid DateRecorded value(s); expected YYYY-MM-DD Date format.", call. = FALSE)
  }

  clean_df <- data.frame(
    StudentId      = as.integer(records$StudentId),
    FullName       = as.character(records$FullName),
    Program        = as.character(records$Program),
    YearLevel      = as.integer(records$YearLevel),
    MidtermGrade   = round(as.numeric(records$MidtermGrade), 2),
    FinalExamGrade = round(as.numeric(records$FinalExamGrade), 2),
    AttendanceRate = round(as.numeric(records$AttendanceRate), 2),
    FinalAverage   = round(as.numeric(records$FinalAverage), 2),
    Remarks        = as.character(records$Remarks),
    DateRecorded   = parsed_dates,
    stringsAsFactors = FALSE
  )

  rownames(clean_df) <- NULL
  clean_df
}

# Input validators
validate_non_empty_string <- function(value, field_name = "Value", to_upper = FALSE) {
  if (is.null(value) || length(value) != 1L || is.na(value)) {
    stop(sprintf("%s must be a non-empty string.", field_name), call. = FALSE)
  }
  cleaned <- trimws(as.character(value))
  if (!nzchar(cleaned)) {
    stop(sprintf("%s cannot be empty.", field_name), call. = FALSE)
  }
  if (isTRUE(to_upper)) {
    cleaned <- toupper(cleaned)
  }
  cleaned
}

validate_year_level <- function(value) {
  if (is.null(value) || length(value) != 1L || is.na(value)) {
    stop("YearLevel must be an integer from 1 to 4.", call. = FALSE)
  }
  raw_str <- trimws(as.character(value))
  if (!grepl("^[1-4]$", raw_str)) {
    stop("YearLevel must be an integer from 1 to 4.", call. = FALSE)
  }
  as.integer(raw_str)
}

validate_score_range <- function(value, field_name = "Score", min_val = 0, max_val = 100) {
  if (is.null(value) || length(value) != 1L || is.na(value)) {
    stop(sprintf("%s must be a number between %.2f and %.2f.", field_name, min_val, max_val), call. = FALSE)
  }
  raw_str <- trimws(as.character(value))
  if (!nzchar(raw_str)) {
    stop(sprintf("%s cannot be empty.", field_name), call. = FALSE)
  }
  num_val <- suppressWarnings(as.numeric(raw_str))
  if (is.na(num_val) || !is.finite(num_val) || num_val < min_val || num_val > max_val) {
    stop(sprintf("%s must be a number between %.2f and %.2f.", field_name, min_val, max_val), call. = FALSE)
  }
  round(num_val, 2)
}

validate_student_id <- function(value) {
  if (is.null(value) || length(value) != 1L || is.na(value)) {
    stop("StudentId must be a valid positive integer (e.g., 2026001).", call. = FALSE)
  }
  raw_str <- trimws(as.character(value))
  if (!grepl("^[0-9]+$", raw_str)) {
    stop("StudentId must be a valid positive integer (e.g., 2026001).", call. = FALSE)
  }
  parsed <- suppressWarnings(as.integer(raw_str))
  if (is.na(parsed) || parsed <= 0L) {
    stop("StudentId must be a valid positive integer (e.g., 2026001).", call. = FALSE)
  }
  parsed
}

# Console input helpers (uses readline() in RStudio, stdin fallback in Rscript)
.spas_io_state <- new.env(parent = emptyenv())
.spas_io_state$stdin_con <- NULL

read_console_input <- function(prompt = "") {
  if (interactive()) {
    return(readline(prompt = prompt))
  }
  cat(prompt)
  if (is.null(.spas_io_state$stdin_con) || !isOpen(.spas_io_state$stdin_con)) {
    .spas_io_state$stdin_con <- file("stdin", open = "r")
  }
  line <- readLines(con = .spas_io_state$stdin_con, n = 1L, warn = FALSE)
  if (length(line) == 0L) {
    return(NA_character_)
  }
  line
}

prompt_non_empty_string <- function(prompt_text, field_name = "Value", to_upper = FALSE) {
  repeat {
    raw <- read_console_input(prompt_text)
    if (is.na(raw)) stop("End of input stream reached.", call. = FALSE)
    result <- tryCatch(
      validate_non_empty_string(raw, field_name = field_name, to_upper = to_upper),
      error = function(e) {
        cat("  [Invalid Input]", conditionMessage(e), "\n")
        NULL
      }
    )
    if (!is.null(result)) return(result)
  }
}

prompt_year_level <- function(prompt_text = "Enter Year Level (1 to 4): ") {
  repeat {
    raw <- read_console_input(prompt_text)
    if (is.na(raw)) stop("End of input stream reached.", call. = FALSE)
    result <- tryCatch(
      validate_year_level(raw),
      error = function(e) {
        cat("  [Invalid Input]", conditionMessage(e), "\n")
        NULL
      }
    )
    if (!is.null(result)) return(result)
  }
}

prompt_numeric_range <- function(prompt_text, field_name = "Score", min_val = 0, max_val = 100) {
  repeat {
    raw <- read_console_input(prompt_text)
    if (is.na(raw)) stop("End of input stream reached.", call. = FALSE)
    result <- tryCatch(
      validate_score_range(raw, field_name = field_name, min_val = min_val, max_val = max_val),
      error = function(e) {
        cat("  [Invalid Input]", conditionMessage(e), "\n")
        NULL
      }
    )
    if (!is.null(result)) return(result)
  }
}

prompt_student_id <- function(prompt_text = "Enter Student ID (e.g., 2026001): ") {
  repeat {
    raw <- read_console_input(prompt_text)
    if (is.na(raw)) stop("End of input stream reached.", call. = FALSE)
    result <- tryCatch(
      validate_student_id(raw),
      error = function(e) {
        cat("  [Invalid Input]", conditionMessage(e), "\n")
        NULL
      }
    )
    if (!is.null(result)) return(result)
  }
}
