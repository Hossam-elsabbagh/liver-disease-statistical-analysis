# Load shared code from a supplied project root, then build one analysis bundle.
load_project <- function(root = ".") {
  for (file in c("data_preprocessing", "plotting_functions", "exploratory_analysis",
                 "statistical_analysis", "hypothesis_testing", "simulation")) {
    source(file.path(root, "R", paste0(file, ".R")), local = globalenv())
  }
  prepare_data(file.path(root, "data", "indian_liver_patient.csv"))
}

