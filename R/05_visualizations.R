# Plot pass and fail counts by program and compare attendance with final averages.
status_colors <- c(Passed = "#08765C", Failed = "#B53543")

report_theme <- function() {
  theme_minimal(base_size = 12) +
    theme(legend.position = "bottom", panel.grid.minor = element_blank(),
          plot.title = element_text(face = "bold", color = "#18304A"),
          panel.grid.major.x = element_blank())
}

create_pass_fail_bar_plot <- function(records) {
  # Keep both categories for every program, including zero counts.
  counts <- as.data.frame(table(Program = records$Program,
                                Remarks = factor(records$Remarks, levels = names(status_colors))))
  dodge <- position_dodge(width = 0.8, preserve = "single")
  ggplot(counts, aes(Program, Freq, fill = Remarks)) +
    geom_col(position = dodge, width = 0.7) +
    geom_text(aes(label = Freq), position = position_dodge(width = 0.8), vjust = -0.45) +
    scale_fill_manual(values = status_colors) +
    scale_y_continuous(breaks = function(x) unique(round(pretty(x))),
                       expand = expansion(mult = c(0, 0.18))) +
    labs(title = "Pass and fail counts by program",
         subtitle = "A final average of 75 or higher earns a passing mark",
         y = "Students", fill = NULL) + report_theme()
}

attendance_r <- function(records) {
  if (nrow(records) < 2 || sd(records$AttendanceRate) == 0 ||
      sd(records$FinalAverage) == 0) return(NA_real_)
  cor(records$AttendanceRate, records$FinalAverage)
}

create_attendance_regression_plot <- function(records) {
  r <- attendance_r(records)
  subtitle <- if (is.na(r)) "Pearson r unavailable: insufficient variation" else
    sprintf("Pearson r = %.3f", r)
  p <- ggplot(records, aes(AttendanceRate, FinalAverage)) +
    geom_hline(yintercept = 75, linetype = "dashed", color = "gray45")
  # Map status only on the points to fit one regression across all students.
  if (nrow(records) >= 2 && sd(records$AttendanceRate) > 0) {
    p <- p + geom_smooth(method = "lm", formula = y ~ x, se = nrow(records) > 2,
                         color = "#194C83", fill = "#A3C9EC")
  }
  p + geom_point(aes(color = Remarks), size = 3.4, alpha = 0.88) +
    scale_color_manual(values = status_colors) +
    labs(title = "Attendance and final average", subtitle = subtitle,
         x = "Attendance (%)", y = "Final average", color = NULL,
         caption = "Dashed line: passing grade (75)") + report_theme()
}

generate_and_save_visualizations <- function(records, output_dir = "output",
                                             display_plots = interactive()) {
  if (!nrow(records)) return(cat("No records to plot.\n"))
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  charts <- list(create_pass_fail_bar_plot(records), create_attendance_regression_plot(records))
  paths <- file.path(output_dir, c("plot1_passed_vs_failed_by_program.png",
                                   "plot2_attendance_vs_final_average.png"))
  for (i in seq_along(charts)) {
    ggsave(paths[i], plot = charts[[i]], width = 8, height = 5,
           units = "in", dpi = 300, bg = "white")
    cat("Saved", paths[i], "\n")
    if (display_plots) print(charts[[i]])
  }
  means <- tapply(records$FinalAverage, records$Program, mean)
  cat("Highest mean final average:", paste(names(means)[means == max(means)], collapse = ", "),
      sprintf("(%.2f)\n", max(means)))
  r <- attendance_r(records)
  if (is.na(r)) cat("Pearson r unavailable. Check sample size and variation.\n") else
    cat(sprintf("Attendance vs. final average: Pearson r = %.3f (association only).\n", r))
  invisible(paths)
}