# Return the row number of a StudentId, or NA if it is invalid or not found.
find_student_row <- function(records, student_id) {
  valid_id <- tryCatch(validate_student_id(student_id),
                       error = function(e) NA_integer_)
  if (is.na(valid_id)) {
    return(NA_integer_)
  }
  match(valid_id, records$StudentId)
}

# ---- Search / Filter ---------------------------------------------------------

# Return the students in one program (not case-sensitive).
filter_by_program <- function(records, program_query) {
  query <- toupper(trimws(program_query))
  dplyr::filter(records, toupper(.data$Program) == .env$query)
}

# Return the students with one remark: "Passed" or "Failed" (not case-sensitive).
filter_by_remarks <- function(records, remarks_query) {
  query <- toupper(trimws(remarks_query))
  dplyr::filter(records, toupper(.data$Remarks) == .env$query)
}

# Search submenu. Only displays records; it never changes them.
prompt_search_filter <- function(records) {
  if (nrow(records) == 0L) {
    cat("No student records to search (0 records in memory).\n")
    return(invisible(records))
  }

  cat("\n--- Search / Filter ---\n")
  cat("[1] Filter by Program\n")
  cat("[2] Filter by Remarks (Passed / Failed)\n")
  choice <- trimws(read_console_input("Choose an option (1-2): "))

  if (choice %in% "1") {
    query <- prompt_non_empty_string(
      "Enter Program (e.g., BSIT, BSCS, BSIS): ", "Program"
    )
    matches <- filter_by_program(records, query)
  } else if (choice %in% "2") {
    query <- prompt_non_empty_string(
      "Enter Remarks (Passed / Failed): ", "Remarks"
    )
    matches <- filter_by_remarks(records, query)
  } else {
    cat("Invalid option. Returning to the main menu.\n")
    return(invisible(records))
  }

  if (nrow(matches) == 0L) {
    cat("No matching records found.\n")
  } else {
    cat("\nMatching records:", nrow(matches), "\n")
    print(matches, row.names = FALSE)
  }

  invisible(records)
}

# ---- Update ------------------------------------------------------------------

# Change both grades, then recalculate FinalAverage and Remarks.
update_student_grades <- function(records, student_id, new_midterm_grade,
                                  new_final_exam_grade) {
  row_index <- find_student_row(records, student_id)
  if (is.na(row_index)) {
    return(list(records = records, found = FALSE, before = NULL, after = NULL))
  }

  midterm <- validate_score_range(new_midterm_grade, "MidtermGrade")
  final_exam <- validate_score_range(new_final_exam_grade, "FinalExamGrade")
  new_average <- compute_final_average(midterm, final_exam)
  old_row <- records[row_index, , drop = FALSE]

  records$MidtermGrade[row_index] <- midterm
  records$FinalExamGrade[row_index] <- final_exam
  records$FinalAverage[row_index] <- new_average
  records$Remarks[row_index] <- compute_remarks(new_average)

  updated_records <- enforce_schema_types(records)
  new_row <- updated_records[row_index, , drop = FALSE]

  list(records = updated_records, found = TRUE, before = old_row, after = new_row)
}

# Ask for a StudentId and new grades, then show Before vs. After.
prompt_update_grades <- function(records) {
  if (nrow(records) == 0L) {
    cat("No student records to update (0 records in memory).\n")
    return(invisible(records))
  }

  student_id <- prompt_student_id("Enter Student ID to update: ")
  row_index <- find_student_row(records, student_id)
  if (is.na(row_index)) {
    cat("Student ID not found. No changes were made.\n")
    return(invisible(records))
  }

  cat("\nCurrent record:\n")
  print(records[row_index, , drop = FALSE], row.names = FALSE)

  new_midterm <- prompt_numeric_range(
    "Enter new Midterm Grade (0-100): ", "MidtermGrade"
  )
  new_final <- prompt_numeric_range(
    "Enter new Final Exam Grade (0-100): ", "FinalExamGrade"
  )
  result <- update_student_grades(records, student_id, new_midterm, new_final)

  shown_columns <- c("MidtermGrade", "FinalExamGrade", "FinalAverage", "Remarks")
  comparison <- cbind(
    Version = c("Before", "After"),
    rbind(result$before[shown_columns], result$after[shown_columns])
  )
  cat("\nGrades updated for", result$after$FullName, "\n")
  print(comparison, row.names = FALSE)

  invisible(result$records)
}

# ---- Delete ------------------------------------------------------------------

# Remove one student by StudentId.
delete_student_record <- function(records, student_id) {
  # Check first: comparing with NA inside filter() would remove every row.
  row_index <- find_student_row(records, student_id)
  if (is.na(row_index)) {
    return(list(records = records, deleted = FALSE, deleted_record = NULL))
  }

  old_row <- records[row_index, , drop = FALSE]
  target_id <- old_row$StudentId
  remaining <- dplyr::filter(records, .data$StudentId != .env$target_id)

  list(
    records = enforce_schema_types(remaining),
    deleted = TRUE,
    deleted_record = old_row
  )
}

# Ask for a StudentId, show the student, and delete only after a "Y".
prompt_delete_record <- function(records) {
  if (nrow(records) == 0L) {
    cat("No student records to delete (0 records in memory).\n")
    return(invisible(records))
  }

  student_id <- prompt_student_id("Enter Student ID to delete: ")
  row_index <- find_student_row(records, student_id)
  if (is.na(row_index)) {
    cat("Student ID not found. Nothing was deleted.\n")
    return(invisible(records))
  }

  cat("\nRecord to delete:\n")
  print(records[row_index, , drop = FALSE], row.names = FALSE)

  repeat {
    answer <- toupper(prompt_non_empty_string(
      "Delete this record? (Y/N): ", "Answer"
    ))
    if (answer %in% c("Y", "N")) break
    cat("Please type Y or N.\n")
  }

  if (answer == "N") {
    cat("Delete cancelled. The record was kept.\n")
    return(invisible(records))
  }

  result <- delete_student_record(records, student_id)
  cat("Deleted:", result$deleted_record$FullName,
      "| Remaining records:", nrow(result$records), "\n")
  invisible(result$records)
}
