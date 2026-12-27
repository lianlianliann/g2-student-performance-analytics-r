# Student Performance & Academic Analytics System (Group 2)

A menu-driven **Student Performance & Academic Analytics System** built from scratch in **R (RStudio)** using base R and `tidyverse` (`dplyr` and `ggplot2`).

## Project Overview

- Manages an in-memory `student_records` `data.frame` with **10 structured columns** (initialized empty with **0 pre-defined records**).
- Supports interactive `readline()` console **CRUD** operations (Create, Read, Search/Filter using `dplyr::filter`, Update Grades with automatic `FinalAverage` & `Remarks` recalculation, and Delete).
- Persists and restores records via local CSV (`write.csv` / `read.csv`).
- Computes overall and per-program **Descriptive Statistics** (Mean, Median, Standard Deviation `sd()`, Highest/Lowest `FinalAverage`, and Passing Rate `%`).
- Generates and exports two **`ggplot2` visualizations**:
  1. Grouped Bar Chart of `Passed` vs. `Failed` counts by `Program`
  2. Scatter Plot with regression trendline comparing `AttendanceRate` vs. `FinalAverage`

## Group 2 Members & Module Structure

| Member | Name | Branch | Module(s) |
| :---: | :--- | :--- | :--- |
| 1 | Lian Luigi Paredes | `ParedesLian` | `R/00_setup_packages.R`, `R/01_data_model.R`, `main.R` |
| 2 | Vince Michael Lasam | `LasamVince` | `R/02_crud_create_read.R` |
| 3 | John Patrick Dela Peña | `DelaPenaJohnPatrick` | `R/03_crud_filter_update_delete.R` |
| 4 | John Rich Nicolas | `NicolasJohnRich` | `R/04_persistence_and_stats.R` |
| 5 | Jeff Petterson Mercado | `MercadoJeffPetterson` | `R/05_visualizations.R` |

## Data Model (`student_records` — 10 Columns)

| Col # | Column Name | R Data Type | Validation / Formula |
| :---: | :--- | :--- | :--- |
| 1 | `StudentId` | `integer` | Auto-increment starting at `2026001` |
| 2 | `FullName` | `character` | Non-empty string |
| 3 | `Program` | `character` | Degree program (e.g., `BSIT`, `BSCS`, `BSIS`) |
| 4 | `YearLevel` | `integer` | Academic year level (`1` to `4`) |
| 5 | `MidtermGrade` | `numeric` | `0.00` to `100.00` |
| 6 | `FinalExamGrade` | `numeric` | `0.00` to `100.00` |
| 7 | `AttendanceRate` | `numeric` | `0.0` to `100.0` |
| 8 | `FinalAverage` | `numeric` | `(MidtermGrade * 0.40) + (FinalExamGrade * 0.60)` |
| 9 | `Remarks` | `character` | `"Passed"` if `FinalAverage >= 75.00`, else `"Failed"` |
| 10 | `DateRecorded` | `Date` | `Sys.Date()` |

## Setup & Running in RStudio

1. Open `g2-student-performance-analytics-r.Rproj` in **RStudio**.
2. Install required packages (`dplyr` and `ggplot2`) once:
   ```r
   source("R/00_setup_packages.R")
   ```
3. Launch the interactive console system:
   ```r
   source("main.R")
   ```

## Team Merge Log and Module Contributions

- `main`: Initialized Group 2 RStudio project scaffold, 10-column data model (`R/01_data_model.R`), and interactive menu controller (`main.R`) — Lian Luigi Paredes (`ParedesLian`).
