# ==============================================================================
# File: R/00_setup_packages.R
# Owner: Member 1 - Lian Luigi Paredes (Branch: ParedesLian)
# Description: Installs (if missing) and verifies required CRAN packages for
#              the Student Performance & Academic Analytics System.
# ==============================================================================

setup_required_packages <- function(
  required_packages = c("dplyr", "ggplot2"),
  repos = "https://cloud.r-project.org"
) {
  cat("Checking required R packages...\n")

  user_lib <- Sys.getenv("R_LIBS_USER")
  if (nzchar(user_lib) && !dir.exists(user_lib)) {
    dir.create(user_lib, recursive = TRUE, showWarnings = FALSE)
    .libPaths(c(user_lib, .libPaths()))
  }

  missing_pkgs <- required_packages[
    !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
  ]

  if (length(missing_pkgs) > 0L) {
    cat("Installing:", paste(missing_pkgs, collapse = ", "), "\n")
    install.packages(missing_pkgs, repos = repos, dependencies = NA)
  } else {
    cat("All required packages are already installed.\n")
  }

  for (pkg in required_packages) {
    if (!requireNamespace(pkg, quietly = TRUE)) {
      stop(sprintf("Failed to install or load package: '%s'.", pkg), call. = FALSE)
    }
    cat(sprintf("  - %-10s : %s\n", pkg, as.character(utils::packageVersion(pkg))))
  }

  cat("Package setup complete.\n")
  invisible(TRUE)
}

if (sys.nframe() == 0L || interactive()) {
  setup_required_packages()
}
