# Run from the project root. Optional executables may be provided through PATH.
required <- c("knitr", "rmarkdown", "readr", "dplyr", "tidyr", "ggplot2", "shiny",
              "bslib", "plotly", "DT", "officer", "flextable", "zip", "ragg", "rvg", "withr")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install these packages before building: ", paste(missing, collapse = ", "))
stopifnot(file.exists("data/indian_liver_patient.csv"))
if (!rmarkdown::pandoc_available()) stop("Pandoc is required to render the notebook.")
source("validation/check_notebook.R")
check_notebook()
for (d in c("outputs/tables", "outputs/results", "outputs/animations", "report/figures",
            "report/tables", "validation")) dir.create(d, showWarnings = FALSE, recursive = TRUE)
source("R/load_project.R")
source("R/project_outputs.R")
source("R/build_report.R")
source("presentation/create_presentation.R", encoding = "UTF-8")
source("validation/validate.R")
message("Loading and analyzing the supplied dataset")
bundle <- build_results(load_project())
message("Writing result tables, figures and animations")
write_results(bundle)
write_animations(bundle)
message("Building the report and Overleaf package")
report_built <- build_report(bundle)
message("Rendering the notebook")
rmarkdown::render("notebook/Liver_Disease_Analysis.Rmd", envir = new.env(parent = globalenv()),
                  quiet = TRUE)
message("Building the editable PowerPoint")
write_presentation(bundle)
message("Validating statistics and deliverables")
validate_project(bundle, report_built)
if (report_built) {
  files <- c("notebook/Liver_Disease_Analysis.Rmd", "report/Liver_Disease_Report.pdf",
             "presentation/Liver_Disease_Presentation.pptx")
  archive <- tempfile(fileext = ".zip")
  zip::zipr(archive, files, mode = "cherry-pick")
  stopifnot(identical(sort(utils::unzip(archive, list = TRUE)$Name), sort(basename(files))))
  stopifnot(file.copy(archive, "DSAI307_Submission.zip", overwrite = TRUE))
  unlink(archive)
} else {
  warning("The submission ZIP was not refreshed because the report was not compiled.")
}
message("Project build complete.")


