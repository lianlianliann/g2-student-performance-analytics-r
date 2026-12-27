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
============================================================
  STUDENT PERFORMANCE & ACADEMIC ANALYTICS SYSTEM (GROUP 2)
============================================================
  Current Records in Memory : 0
------------------------------------------------------------
  [1] Add Student Record (Create)
  [2] View All Student Records (Read)
  [3] Search / Filter Records (Program or Remarks)
  [4] Update Student Grades (Auto-Recalculate)
  [5] Delete Student Record
  [6] View Statistical Summary (Overall & Per-Program)
  [7] Generate & Save ggplot2 Visualizations
  [8] Save Records to CSV (Export)
  [9] Load Records from CSV (Import)
  [0] Exit System
============================================================
```

### Menu Operations

| Option | Operation | Description |
| :---: | :--- | :--- |
| 1 | Create | Adds a new student record |
| 2 | Read | Displays all student records |
| 3 | Search and Filter | Retrieves records by program or remarks |
| 4 | Update | Modifies grades and recalculates results |
| 5 | Delete | Removes a selected student record |
| 6 | Statistical Summary | Displays overall and per-program statistics |
| 7 | Data Visualization | Generates and exports both charts |
| 8 | Save CSV | Exports current records to a CSV file |
| 9 | Load CSV | Imports previously saved student records |
| 0 | Exit | Terminates the current application session |

## 9. Descriptive Statistical Analysis

The system provides descriptive statistical analysis at two levels:

- Overall academic performance of all student records.
- Academic performance grouped by degree program.

### 9.1 Statistical Measures

| Statistical Measure | Description | R Implementation |
| :--- | :--- | :--- |
| Total Students | Total number of student records | `n()` |
| Mean | Arithmetic average of final grades | `mean()` |
| Median | Middle value of final averages | `median()` |
| Standard Deviation | Sample variability of final averages | `sd()` |
| Highest Final Average | Maximum recorded final average | `max()` |
| Lowest Final Average | Minimum recorded final average | `min()` |
| Passed Count | Number of students who passed | `sum()` |
| Failed Count | Number of students who failed | `sum()` |
| Passing Rate | Percentage of students who passed | `mean()` multiplied by 100 |

### 9.2 Passing Rate Computation

The passing rate represents the percentage of students who obtained a final average of at least 75.00.

```r
PassingRatePct <- 100 * mean(Remarks == "Passed")
```

### 9.3 Statistical Data Handling

- Statistical summaries are computed using the current student records.
- Program-specific summaries use `dplyr::group_by()` and `dplyr::summarise()`.
- Displayed numerical results are rounded to two decimal places where applicable.
- Standard deviation is reported as `NA` when only one observation is available.
- Empty datasets are handled through informative console messages.

## 10. Data Visualization and Graphical Analysis

The system generates two graphical representations of academic performance using `ggplot2`.

### 10.1 Passed and Failed Students by Program

A grouped bar chart compares the number of students who passed and failed within each academic program.

#### Visualization Features

- Side-by-side comparison of academic remarks.
- Student counts grouped by program.
- Numerical labels indicating the number of students.
- Zero-count categories retained for comparison.
- Consistent color representation for academic remarks.
- Descriptive chart title, axis labels, and legend.

| Chart Component | Description |
| :--- | :--- |
| Chart Type | Grouped Bar Chart |
| X-Axis | Academic Program |
| Y-Axis | Number of Students |
| Green | Passed |
| Red | Failed |

**Generated Output**

```text
output/plot1_passed_vs_failed_by_program.png
```

### 10.2 Attendance Rate and Final Average

A scatter plot illustrates the relationship between student attendance rates and final academic averages.

#### Visualization Features

- Individual data points representing student records.
- Color-coded academic remarks.
- Linear regression trendline when sufficient attendance variation is available.
- Confidence interval when sufficient observations are available.
- Horizontal dashed reference line indicating the passing grade of 75.
- Pearson correlation coefficient when mathematically defined.

| Chart Component | Description |
| :--- | :--- |
| Chart Type | Scatter Plot |
| X-Axis | Attendance Rate (%) |
| Y-Axis | Final Average |
| Trendline | Linear Regression |
| Reference Line | Passing Grade of 75 |
| Correlation Measure | Pearson Correlation Coefficient |

**Generated Output**

```text
output/plot2_attendance_vs_final_average.png
```

### 10.3 Pearson Correlation

The Pearson correlation coefficient measures the direction and strength of the linear relationship between attendance rates and final averages.

| Correlation Value | Interpretation |
| :--- | :--- |
| Approaching +1 | Strong positive linear relationship |
| Approaching 0 | Weak or negligible linear relationship |
| Approaching -1 | Strong negative linear relationship |

The correlation coefficient describes statistical association and does not establish a causal relationship between attendance and academic performance.

### 10.4 Automated Data Insights

The visualization module also displays the following information through the RStudio Console:

- Academic program with the highest mean final average.
- Mean final average of the highest-performing program.
- Pearson correlation between attendance and final average.
- File locations of successfully exported visualizations.

### 10.5 Chart Export Specifications

Both charts are automatically exported using `ggsave()`.

| Specification | Value |
| :--- | :--- |
| File Format | PNG |
| Width | 8 inches |
| Height | 5 inches |
| Resolution | 300 DPI |
| Image Dimensions | 2400 × 1500 pixels |
| Background | White |
| Output Directory | `output/` |

The output directory is automatically created when it does not exist.

## 11. CSV Persistence and Data Management

The system supports local data persistence through CSV file export and import operations.

### 11.1 Saving Student Records

Select Option `8` to export the current student records.

The default file location is:

```text
data/student_records.csv
```

The system uses `write.csv()` to save the student records without additional row number columns.

Users may specify an alternative file path. Confirmation is requested before overwriting an existing file.

### 11.2 Loading Student Records

Select Option `9` to import student records from a previously saved CSV file.

The system uses `read.csv()` and performs validation before loading the records into memory.

The import process includes:

- Verification of file existence.
- Validation of the required ten columns.
- Validation of student identifiers.
- Detection of duplicate student identifiers.
- Validation of grades, attendance rates, and year levels.
- Restoration of required data types.
- Recalculation of final averages and academic remarks.
- Validation of recorded dates.
- Reconciliation of the student ID counter.

When records already exist in memory, the system requests confirmation before replacing them.

### 11.3 Data Persistence Behavior

The application initializes with zero predefined records during each new session.

Users must explicitly save records before exiting and load the corresponding CSV file when continuing a previous session.

## 12. Input Validation and Error Handling

The system implements validation mechanisms to maintain data consistency and reduce invalid entries.

| Validation Category | Implemented Behavior |
| :--- | :--- |
| Full Name | Rejects empty input |
| Academic Program | Rejects empty input and converts text to uppercase |
| Year Level | Accepts integers from 1 to 4 |
| Midterm Grade | Accepts numerical values from 0 to 100 |
| Final Examination Grade | Accepts numerical values from 0 to 100 |
| Attendance Rate | Accepts numerical values from 0 to 100 |
| Student ID | Validates positive integer identifiers |
| Record Retrieval | Handles nonexistent student records |
| Grade Modification | Recalculates final averages and remarks |
| Record Deletion | Requires user confirmation |
| Empty Dataset | Displays appropriate informational messages |
| CSV Import | Checks file structure and validates imported records |
| CSV Export | Requests confirmation before overwriting |
| Statistical Analysis | Handles insufficient observations |
| Data Visualization | Handles empty records and undefined correlation values |

## 13. Installation and Execution

### Step 1. Install Required Software

Ensure that the following applications are installed:

- R
- RStudio
- Git

### Step 2. Clone the Repository

Run the following commands in the terminal:

```bash
git clone https://github.com/lianlianliann/g2-student-performance-analytics-r.git
cd g2-student-performance-analytics-r
```

### Step 3. Open the RStudio Project

Open the following project file in RStudio:

```text
g2-student-performance-analytics-r.Rproj
```

### Step 4. Install Required Packages

Run the following command in the RStudio Console:

```r
source("R/00_setup_packages.R")
```

The setup script checks and installs the following dependencies:

- `dplyr`
- `ggplot2`

### Step 5. Launch the Application

Run the following command in the RStudio Console:

```r
source("main.R")
```

The application initializes the student records data frame and displays the interactive system menu.

### Step 6. Use the System

Enter the numerical option corresponding to the desired operation.

Users may begin by manually encoding student records through Option `1` or importing a compatible CSV file through Option `9`.

## 14. Functional Testing

The integrated application was tested using seven fictional student records covering BSIT, BSCS, and BSIS.

The testing process included student record creation, retrieval, filtering, grade modification, deletion, statistical analysis, CSV persistence, and visualization generation.

### 14.1 Functional Test Results

| Test Case | Expected Result | Status |
| :--- | :--- | :---: |
| System Initialization | Empty data frame with ten columns | Passed |
| Student Creation | Valid student record with generated ID | Passed |
| Record Retrieval | Display existing student records | Passed |
| Program Filtering | Display matching academic programs | Passed |
| Remarks Filtering | Display matching academic remarks | Passed |
| Grade Modification | Recalculate final average and remarks | Passed |
| Record Deletion | Remove selected record | Passed |
| Overall Statistics | Generate statistical summary | Passed |
| Program Statistics | Generate grouped statistical summaries | Passed |
| CSV Export | Save student records successfully | Passed |
| CSV Import | Restore exported student records | Passed |
| Grouped Bar Chart | Generate academic remarks visualization | Passed |
| Scatter Plot | Generate attendance and grade visualization | Passed |
| PNG Export | Generate both 2400 × 1500 image files | Passed |
| System Exit | Terminate the application successfully | Passed |

### 14.2 Sample Statistical Test Results

Following one grade modification and one record deletion, the test dataset contained six student records.

| Statistical Measure | Test Result |
| :--- | ---: |
| Total Students | 6 |
| Mean Final Average | 81.07 |
| Median Final Average | 83.00 |
| Standard Deviation | 10.46 |
| Highest Final Average | 93.80 |
| Lowest Final Average | 67.00 |
| Passed Students | 4 |
| Failed Students | 2 |
| Passing Rate | 66.67% |
| Pearson Correlation | 0.861 |

These results were obtained from a controlled functional test using fictional student records. Actual system outputs depend on the records entered or imported by the user.

## 15. Documentation and Screenshots

Project documentation and supporting screenshots are organized according to their corresponding categories.

| Directory | Contents |
| :--- | :--- |
| `screenshots/01_source_code/` | R source code implementation |
| `screenshots/02_console_outputs/` | CRUD operations, statistical summaries, and CSV execution |
| `screenshots/03_ggplot2_charts/` | Generated graphical visualizations |
| `screenshots/04_github_branches/` | GitHub branch documentation |
| `screenshots/05_merge_conflict/` | Merge conflict and resolution evidence |
| `screenshots/06_group_presenting/` | Group presentation screenshots |

## 16. Version Control and Collaboration

The project follows a branch-based collaborative development workflow using Git and GitHub.

Each member maintains an individual branch following the required `LastNameFirst` naming convention.

### Development Workflow

1. Clone the shared GitHub repository.
2. Create an individual development branch.
3. Implement the assigned system module.
4. Perform independent functional testing.
5. Commit changes to the individual branch.
6. Push changes to the remote repository.
7. Submit a pull request.
8. Review and integrate the module into the main branch.
9. Perform integrated system testing.
10. Document development activities and system outputs.

### Branch Structure

| Branch | Assigned Member | Purpose |
| :--- | :--- | :--- |
| `main` | Group 2 | Integrated application |
| `ParedesLian` | Lian Luigi Paredes | System foundation and menu controller |
| `LasamVince` | Vince Michael Lasam | Student creation and retrieval |
| `DelaPenaJohnPatrick` | John Patrick Dela Peña | Filtering, updating, and deletion |
| `NicolasJohnRich` | John Rich Nicolas | CSV persistence and statistical analysis |
| `MercadoJeffPetterson` | Jeff Petterson Mercado | Data visualization and documentation |

### Merge Conflict Resolution Procedure

When incompatible changes occur during branch integration, the following procedure is applied:

1. Identify the files containing conflicting changes.
2. Review the conflicting contributions from both branches.
3. Determine which changes should be retained or combined.
4. Remove Git conflict markers after resolving the differences.
5. Commit the resolved changes.
6. Verify the successful integration of the affected files.
7. Capture screenshots of the conflict and its resolution for project documentation.

## Team Merge Log and Integration History

### System Foundation

**Contributor:** Lian Luigi Paredes  
**Branch:** `ParedesLian`  
**Status:** Integrated

- Initialized the Group 2 RStudio project.
- Established the GitHub repository structure.
- Implemented package installation and dependency verification.
- Created the ten-column student data model.
- Implemented reusable input validation functions.
- Developed automatic grade computation and academic remarks.
- Implemented the interactive main menu and module controller.

### Pull Request #1 — Data Visualization

**Contributor:** Jeff Petterson Mercado  
**Branch:** `MercadoJeffPetterson`  
**Status:** Merged  
**Pull Request:** [View Pull Request #1](https://github.com/lianlianliann/g2-student-performance-analytics-r/pull/1)

- Implemented the grouped bar chart of passed and failed students.
- Developed the attendance and final average scatter plot.
- Added a linear regression trendline.
- Implemented Pearson correlation analysis.
- Added automatic generation of academic performance insights.
- Implemented high-resolution PNG export.

### Pull Request #2 — Student Creation and Retrieval

**Contributor:** Vince Michael Lasam  
**Branch:** `LasamVince`  
**Status:** Merged  
**Pull Request:** [View Pull Request #2](https://github.com/lianlianliann/g2-student-performance-analytics-r/pull/2)

- Implemented interactive student record creation.
- Integrated automatic student ID generation.
- Applied input validation and grade computation.
- Implemented the display of all student records.
- Added empty dataset handling.

### Pull Request #3 — Search, Filter, Update, and Delete

**Contributor:** John Patrick Dela Peña  
**Branch:** `DelaPenaJohnPatrick`  
**Status:** Merged  
**Pull Request:** [View Pull Request #3](https://github.com/lianlianliann/g2-student-performance-analytics-r/pull/3)

- Implemented student filtering by program and academic remarks.
- Developed student identification and record retrieval functions.
- Implemented interactive grade modification.
- Added automatic recalculation of final averages and remarks.
- Implemented record deletion with confirmation.
- Added handling for invalid and nonexistent student identifiers.

### Pull Request #4 — CSV Persistence and Statistical Analysis

**Contributor:** John Rich Nicolas  
**Branch:** `NicolasJohnRich`  
**Status:** Merged  
**Pull Request:** [View Pull Request #4](https://github.com/lianlianliann/g2-student-performance-analytics-r/pull/4)

- Implemented CSV export and import operations.
- Added imported data validation and schema restoration.
- Implemented overall descriptive statistical analysis.
- Developed program-specific statistical summaries.
- Added passing rate computation.
- Implemented handling of missing files and insufficient observations.

### Integration Summary

| Component | Integration Status |
| :--- | :---: |
| Package Setup | Completed |
| Data Model | Completed |
| Input Validation | Completed |
| Main Menu | Completed |
| Create and Read Operations | Completed |
| Search and Filtering | Completed |
| Grade Modification | Completed |
| Record Deletion | Completed |
| CSV Persistence | Completed |
| Descriptive Statistical Analysis | Completed |
| Data Visualization | Completed |

All core application modules have been successfully integrated into the `main` branch.