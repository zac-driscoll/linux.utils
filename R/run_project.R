#' Run an MMSD project
#'
#' Executes a standardized MMSD project by calling the project's
#' shell runner script. This provides a language-agnostic interface
#' for launching automated workflows.
#'
#' The project is expected to contain a shell script (by default
#' `scripts/shell/run_project.sh`) which handles orchestration
#' for the project. Internally, the project may utilize R, Python,
#' Rust, Quarto, shell scripts, or other tools available on the server.
#'
#' @param path Character. Path to the project directory.
#'
#' @param runner Character. Relative path to the runner script
#' within the project directory.
#'
#' @param echo Logical. If `TRUE`, console output is printed
#' directly to the current R session. If `FALSE`, output is
#' captured and returned by `system2()`.
#'
#' @return Invisibly returns the exit status from `system2()`.
#'
#' @examples
#' \dontrun{
#' run_project(
#'   "/srv/posit/sysmon_shared/projects/data_requests/2026-arora-inf-eff-plots"
#' )
#'
#' run_project(
#'   path = "/srv/posit/sysmon_shared/projects/example_project",
#'   echo = FALSE
#' )
#' }
#'
#' @export
#'
#' @family project orchestration
run_project <- function(path,
                        runner = "scripts/shell/run_project.sh",
                        echo = TRUE) {

  path <- normalizePath(path, mustWork = TRUE)

  runner_path <- file.path(path, runner)

  if (!file.exists(runner_path)) {
    stop("Runner script not found: ", runner_path)
  }

  if (!file.access(runner_path, mode = 1) == 0) {
    stop("Runner script exists but is not executable: ", runner_path)
  }

  system2(
    command = runner_path,
    args = shQuote(path),
    stdout = if (echo) "" else TRUE,
    stderr = if (echo) "" else TRUE
  )
}