# Validate student details, assign an ID, calculate grades and display records.
add_student_record <- function(records, full_name, program, year_level,
                               midterm_grade, final_exam_grade, attendance_rate,
                               last_issued_id = 2026000L, date_recorded = Sys.Date()) {
  id <- generate_next_student_id(records, last_issued_id)
  mid <- validate_score_range(midterm_grade, "MidtermGrade")
  final <- validate_score_range(final_exam_grade, "FinalExamGrade")
  avg <- compute_final_average(mid, final)
  student <- data.frame(
    StudentId = id,
    FullName = validate_non_empty_string(full_name, "FullName"),
    Program = validate_non_empty_string(program, "Program", to_upper = TRUE),
    YearLevel = validate_year_level(year_level),
    MidtermGrade = mid, FinalExamGrade = final,
    AttendanceRate = validate_score_range(attendance_rate, "AttendanceRate"),
    FinalAverage = avg, Remarks = compute_remarks(avg),
    DateRecorded = as.Date(date_recorded), stringsAsFactors = FALSE
  )
  updated <- enforce_schema_types(rbind(records, student))
  list(records = updated, added_record = student, last_issued_id = id)
}

prompt_add_student <- function(records, last_issued_id = 2026000L) {
  name <- prompt_non_empty_string("Full name: ", "FullName")
  program <- prompt_non_empty_string("Program (e.g., BSIT, BSCS, BSIS): ", "Program", TRUE)
  year <- prompt_year_level()
  mid <- prompt_numeric_range("Midterm grade (0-100): ", "MidtermGrade")
  final <- prompt_numeric_range("Final exam (0-100): ", "FinalExamGrade")
  attendance <- prompt_numeric_range("Attendance % (0-100): ", "AttendanceRate")
  result <- add_student_record(records, name, program, year, mid, final, attendance, last_issued_id)
  cat("Student added successfully.\n")
  print(result$added_record, row.names = FALSE)
  result[c("records", "last_issued_id")]
}

view_all_records <- function(records) {
  if (!nrow(records)) {
    cat("No student records found (0 records in memory).\n")
  } else {
    cat("Total students:", nrow(records), "\n")
    print(records, row.names = FALSE)
  }
  invisible(records)
}
