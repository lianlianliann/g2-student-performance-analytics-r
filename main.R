# ==============================================================================
# File: main.R
# Owner: Member 1 - Lian Luigi Paredes (Branch: ParedesLian)
# Project: Student Performance & Academic Analytics System (Group 2)
# Description: Main entry point & interactive readline() console menu loop.
#              Initializes an empty 10-column student_records data.frame (0
#              pre-defined records) and dynamically loads all R/ modules.
# ==============================================================================

load_system_dependencies <- function() {
  required <- c("dplyr", "ggplot2")
  missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]

  if (length(missing) > 0L) {
    stop(
      sprintf(
        "Missing required package(s): %s.\nRun `source('R/00_setup_packages.R')` first.",
        paste(missing, collapse = ", ")
      ),
      call. = FALSE
    )
  }

  suppressPackageStartupMessages({
    library(dplyr)
    library(ggplot2)
  })
}

# Load data model first, then any teammate scripts added in R/
source_system_modules <- function(module_dir = "R") {
  core_model <- file.path(module_dir, "01_data_model.R")
  if (!file.exists(core_model)) {
    stop(
      sprintf("Core module not found: '%s'. Run from the project root folder.", core_model),
      call. = FALSE
    )
  }

  source(core_model, local = FALSE)

  all_scripts <- sort(list.files(module_dir, pattern = "\\.R$", full.names = TRUE))
  extra_scripts <- all_scripts[
    !(basename(all_scripts) %in% c("00_setup_packages.R", "01_data_model.R"))
  ]

  for (fpath in extra_scripts) {
    source(fpath, local = FALSE)
  }

  invisible(c(core_model, extra_scripts))
}

invoke_module_fn <- function(fn_name, ..., module_label = fn_name, fallback = NULL) {
  if (!exists(fn_name, mode = "function")) {
    cat(sprintf("\n[Pending] %s (`%s`) is not loaded yet.\n", module_label, fn_name))
    return(fallback)
  }
  do.call(get(fn_name, mode = "function"), list(...))
}

print_main_menu <- function(record_count) {
  cat("\n============================================================\n")
  cat("  STUDENT PERFORMANCE & ACADEMIC ANALYTICS SYSTEM (GROUP 2)\n")
  cat("============================================================\n")
  cat(sprintf("  Current Records in Memory : %d\n", record_count))
  cat("------------------------------------------------------------\n")
  cat("  [1] Add Student Record (Create)\n")
  cat("  [2] View All Student Records (Read)\n")
  cat("  [3] Search / Filter Records (Program or Remarks)\n")
  cat("  [4] Update Student Grades (Auto-Recalculate)\n")
  cat("  [5] Delete Student Record\n")
  cat("  [6] View Statistical Summary (Overall & Per-Program)\n")
  cat("  [7] Generate & Save ggplot2 Visualizations\n")
  cat("  [8] Save Records to CSV (Export)\n")
  cat("  [9] Load Records from CSV (Import)\n")
  cat("  [0] Exit System\n")
  cat("============================================================\n")
}

run_app <- function() {
  load_system_dependencies()
  source_system_modules("R")

  # Start with 0 pre-defined records
  student_records <- create_empty_student_records()
  last_issued_id  <- 2026000L

  cat("\nInitialized `student_records` data.frame with 0 records and 10 columns.\n")

  repeat {
    print_main_menu(nrow(student_records))
    raw_choice <- read_console_input("Select an option [0-9]: ")

    if (is.na(raw_choice)) {
      cat("\nEnd of input detected. Exiting system.\n")
      break
    }

    choice <- trimws(raw_choice)

    if (choice == "1") {
      res <- invoke_module_fn(
        "prompt_add_student",
        student_records,
        last_issued_id,
        module_label = "Create Student Record (Member 2)",
        fallback = list(records = student_records, last_issued_id = last_issued_id)
      )
      student_records <- res$records
      last_issued_id  <- res$last_issued_id
    } else if (choice == "2") {
      invoke_module_fn(
        "view_all_records",
        student_records,
        module_label = "View All Records (Member 2)"
      )
    } else if (choice == "3") {
      invoke_module_fn(
        "prompt_search_filter",
        student_records,
        module_label = "Search / Filter Records (Member 3)"
      )
    } else if (choice == "4") {
      student_records <- invoke_module_fn(
        "prompt_update_grades",
        student_records,
        module_label = "Update Student Grades (Member 3)",
        fallback = student_records
      )
    } else if (choice == "5") {
      student_records <- invoke_module_fn(
        "prompt_delete_record",
        student_records,
        module_label = "Delete Student Record (Member 3)",
        fallback = student_records
      )
    } else if (choice == "6") {
      invoke_module_fn(
        "display_statistical_summary",
        student_records,
        module_label = "Statistical Summary (Member 4)"
      )
    } else if (choice == "7") {
      invoke_module_fn(
        "generate_and_save_visualizations",
        student_records,
        module_label = "ggplot2 Visualizations (Member 5)"
      )
    } else if (choice == "8") {
      invoke_module_fn(
        "prompt_save_csv",
        student_records,
        module_label = "Save Records to CSV (Member 4)"
      )
    } else if (choice == "9") {
      res <- invoke_module_fn(
        "prompt_load_csv",
        student_records,
        last_issued_id,
        module_label = "Load Records from CSV (Member 4)",
        fallback = list(records = student_records, last_issued_id = last_issued_id)
      )
      student_records <- res$records
      last_issued_id  <- res$last_issued_id
    } else if (choice == "0") {
      cat("\nExiting Student Performance & Academic Analytics System. Goodbye!\n")
      break
    } else {
      cat("\n[Invalid Option] Please enter a number from 0 to 9.\n")
    }
  }

  invisible(student_records)
}

if (!isTRUE(getOption("spas.disable_autostart"))) {
  run_app()
}
