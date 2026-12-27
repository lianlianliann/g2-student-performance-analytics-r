# Student Performance & Academic Analytics System (Group 2)

A menu-driven Student Performance and Academic Analytics System developed using **R Programming and RStudio**. The system provides interactive student record management, automated grade computation, CSV data persistence, descriptive statistical analysis, and data visualization using Base R, `dplyr`, and `ggplot2`.

## 1. Project Overview

The Student Performance and Academic Analytics System enables users to manage student academic records through an interactive console-based application.

The system initializes an empty data frame containing ten predefined columns and allows users to create, retrieve, filter, update, delete, analyze, and export student records.

All core functional modules have been implemented and integrated into the main branch.

## 2. System Features

### Student Record Management

- Automatic generation of unique student IDs.
- Interactive student information encoding.
- Input validation and error handling.
- Automatic computation of weighted final averages.
- Automatic assignment of academic remarks.
- Automatic recording of enrollment data entry dates.
- Display of all existing student records.

### Search and Filtering

- Search and filter student records by academic program.
- Filter students according to Passed or Failed remarks.
- Case-insensitive filtering using `dplyr::filter()`.
- Display matching records and result counts.
- Handle empty datasets and unsuccessful searches.

### Record Modification

- Update student grades using a unique student ID.
- Automatically recalculate final averages and remarks.
- Display student information before and after modification.
- Delete student records with confirmation.
- Preserve the original data frame structure after deletion.

### Data Persistence

- Export student records to a local CSV file.
- Import previously saved student records.
- Validate imported data and restore column data types.
- Prevent duplicate student identifiers during import.
- Handle missing and invalid CSV files.
- Require confirmation before replacing existing records.

### Academic Analytics

- Overall descriptive statistical analysis.
- Program-specific statistical analysis.
- Calculation of academic passing rates.
- Identification of highest and lowest final averages.
- Comparison of academic performance across programs.

### Data Visualization

- Grouped bar chart of passed and failed students by program.
- Scatter plot comparing attendance rates and final averages.
- Linear regression trendline.
- Pearson correlation coefficient.
- Automatic identification of the highest-performing program by mean final average.
- Automatic export of high-resolution PNG visualizations.

## 3. Group Members and Module Assignments

| Member | Name | GitHub Branch | Responsibility |
| :---: | :--- | :--- | :--- |
| 1 | Lian Luigi Paredes | `ParedesLian` | System setup, data model, validation helpers, and main menu |
| 2 | Vince Michael Lasam | `LasamVince` | Student record creation and retrieval |
| 3 | John Patrick Dela Peña | `DelaPenaJohnPatrick` | Search, filtering, grade updates, and record deletion |
| 4 | John Rich Nicolas | `NicolasJohnRich` | CSV persistence and descriptive statistical analysis |
| 5 | Jeff Petterson Mercado | `MercadoJeffPetterson` | Data visualization and technical documentation |

## 4. Project Directory Structure

```text
g2-student-performance-analytics-r/
│
├── R/
│   ├── 00_setup_packages.R
│   ├── 01_data_model.R
│   ├── 02_crud_create_read.R
│   ├── 03_crud_filter_update_delete.R
│   ├── 04_persistence_and_stats.R
│   └── 05_visualizations.R
│
├── data/
│   └── student_records.csv              (generated)
│
├── output/
│   ├── plot1_passed_vs_failed_by_program.png   (generated)
│   └── plot2_attendance_vs_final_average.png   (generated)
│
├── screenshots/
│   ├── 01_source_code/
│   ├── 02_console_outputs/
│   ├── 03_ggplot2_charts/
│   ├── 04_github_branches/
│   ├── 05_merge_conflict/
│   └── 06_group_presenting/
│
├── main.R
├── README.md
├── .gitignore
└── g2-student-performance-analytics-r.Rproj
```

CSV files and visualization outputs are generated during system execution.

## 5. Technologies and Dependencies

| Technology | Purpose |
| :--- | :--- |
| R Programming | Primary programming language |
| RStudio | Integrated development environment |
| Base R | Data structures, calculations, console interaction, and file management |
| dplyr | Data manipulation, filtering, grouping, and statistical analysis |
| ggplot2 | Data visualization and graphical analysis |
| Git | Version control and change tracking |
| GitHub | Collaborative development and module integration |
| CSV | Local data storage and retrieval |

### Required R Packages

```r
library(dplyr)
library(ggplot2)
```

The package setup script automatically checks and installs missing dependencies.

## 6. Data Model Specifications

The system uses an in-memory data frame named `student_records`, consisting of ten structured columns.

The data frame initializes with zero predefined student records.

| No. | Column Name | Data Type | Description and Validation |
| :---: | :--- | :--- | :--- |
| 1 | `StudentId` | Integer | Unique auto-incrementing identifier starting at 2026001 |
| 2 | `FullName` | Character | Student's full name, which cannot be empty |
| 3 | `Program` | Character | Academic degree program converted to uppercase |
| 4 | `YearLevel` | Integer | Academic year level ranging from 1 to 4 |
| 5 | `MidtermGrade` | Numeric | Midterm grade ranging from 0.00 to 100.00 |
| 6 | `FinalExamGrade` | Numeric | Final examination grade ranging from 0.00 to 100.00 |
| 7 | `AttendanceRate` | Numeric | Attendance percentage ranging from 0.00 to 100.00 |
| 8 | `FinalAverage` | Numeric | Automatically computed weighted final average |
| 9 | `Remarks` | Character | Automatically assigned academic status |
| 10 | `DateRecorded` | Date | Date of record creation using `Sys.Date()` |

### 6.1 Final Average Computation

The final average is calculated using a weighted grading system.

| Grade Component | Weight |
| :--- | ---: |
| Midterm Grade | 40% |
| Final Examination Grade | 60% |
| **Total** | **100%** |

```r
FinalAverage <- round(
  (MidtermGrade * 0.40) + (FinalExamGrade * 0.60),
  2
)
```

### 6.2 Academic Remarks

Academic remarks are automatically determined based on the computed final average.

```r
Remarks <- ifelse(FinalAverage >= 75.00, "Passed", "Failed")
```

| Final Average | Remarks |
| :--- | :--- |
| 75.00 and above | Passed |
| Below 75.00 | Failed |

### 6.3 Sample Grade Computation

| Attribute | Sample Value |
| :--- | ---: |
| Midterm Grade | 85.00 |
| Final Examination Grade | 90.00 |
| Midterm Contribution | 34.00 |
| Final Examination Contribution | 54.00 |
| Final Average | 88.00 |
| Remarks | Passed |

The example is provided for demonstration purposes. Student records are not hardcoded into the application.

## 7. System Architecture and Module Implementation

The application follows a modular programming approach. Each R script performs a specific set of responsibilities, while `main.R` manages system execution and interaction between modules.

### 7.1 Package Setup

**Source File:** `R/00_setup_packages.R`

The package setup module verifies the availability of the required R packages and installs missing dependencies.

| Function | Description |
| :--- | :--- |
| `setup_required_packages()` | Checks, installs, and verifies required R packages |

### 7.2 Data Model and Validation

**Source File:** `R/01_data_model.R`

This module defines the structure of student records and provides reusable functions for input validation, grade computation, and data type enforcement.

| Function | Description |
| :--- | :--- |
| `create_empty_student_records()` | Initializes the empty ten-column data frame |
| `generate_next_student_id()` | Generates the next available student identifier |
| `compute_final_average()` | Calculates the weighted final average |
| `compute_remarks()` | Determines the academic status |
| `enforce_schema_types()` | Restores the required column data types |
| `validate_non_empty_string()` | Validates required character inputs |
| `validate_year_level()` | Validates academic year levels |
| `validate_score_range()` | Validates numerical grades and attendance rates |
| `validate_student_id()` | Validates student identifiers |
| `read_console_input()` | Handles console-based user input |
| `prompt_non_empty_string()` | Prompts users for valid character inputs |
| `prompt_year_level()` | Prompts users for a valid year level |
| `prompt_numeric_range()` | Prompts users for numerical values within an accepted range |
| `prompt_student_id()` | Prompts users for a valid student identifier |

### 7.3 Student Record Creation and Retrieval

**Source File:** `R/02_crud_create_read.R`

This module manages the creation and display of student academic records.

| Function | Description |
| :--- | :--- |
| `add_student_record()` | Creates and appends a validated student record |
| `prompt_add_student()` | Collects student information through interactive console prompts |
| `view_all_records()` | Displays all available student records |

The module automatically generates student identifiers, computes final averages, determines academic remarks, and records the date of entry.

### 7.4 Search, Filter, Update, and Delete

**Source File:** `R/03_crud_filter_update_delete.R`

This module provides functions for locating, filtering, modifying, and deleting existing student records.

| Function | Description |
| :--- | :--- |
| `find_student_row()` | Locates a student record using its unique identifier |
| `filter_by_program()` | Filters student records according to academic program |
| `filter_by_remarks()` | Filters students according to academic remarks |
| `prompt_search_filter()` | Provides an interactive filtering submenu |
| `update_student_grades()` | Modifies grades and recalculates academic results |
| `prompt_update_grades()` | Handles interactive grade modification |
| `delete_student_record()` | Removes a specified student record |
| `prompt_delete_record()` | Requests confirmation before deleting a record |

Search and filtering operations use `dplyr::filter()` to retrieve matching records.

### 7.5 CSV Persistence and Statistical Analysis

**Source File:** `R/04_persistence_and_stats.R`

This module manages local CSV storage, data retrieval, and descriptive statistical computations.

| Function | Description |
| :--- | :--- |
| `save_records_csv()` | Exports student records to a CSV file |
| `load_records_csv()` | Imports and validates records from a CSV file |
| `csv_path()` | Retrieves a user-defined or default CSV file path |
| `prompt_save_csv()` | Handles interactive CSV export |
| `prompt_load_csv()` | Handles interactive CSV import |
| `compute_overall_statistics()` | Calculates overall descriptive statistics |
| `compute_program_statistics()` | Calculates program-specific descriptive statistics |
| `display_statistical_summary()` | Displays formatted statistical results |

### 7.6 Data Visualization

**Source File:** `R/05_visualizations.R`

This module uses `ggplot2` to generate graphical representations of student academic performance and attendance.

| Function | Description |
| :--- | :--- |
| `report_theme()` | Applies consistent formatting and styling across visualizations |
| `create_pass_fail_bar_plot()` | Generates the grouped bar chart |
| `attendance_r()` | Computes the Pearson correlation coefficient |
| `create_attendance_regression_plot()` | Generates the scatter plot and regression trendline |
| `generate_and_save_visualizations()` | Generates, displays, and exports both charts |

### 7.7 Main System Controller

**Source File:** `main.R`

The main system controller manages application initialization, module loading, menu navigation, and the current student records stored in memory.

| Function | Description |
| :--- | :--- |
| `load_system_dependencies()` | Loads required R packages |
| `source_system_modules()` | Loads the available R modules |
| `invoke_module_fn()` | Executes the requested module function |
| `print_main_menu()` | Displays the interactive system menu |
| `run_app()` | Controls the main application loop |

## 8. Main System Menu

The application provides the following interactive console menu.

```text
