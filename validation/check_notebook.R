# The standalone notebook must reproduce the same analysis as the modular build.
check_notebook <- function() {
  lines <- readLines("notebook/Liver_Disease_Analysis.Rmd", encoding = "UTF-8")
  chunk <- function(label) {
    start <- which(startsWith(lines, paste0("```{r ", label)))
    if (length(start) != 1L) stop("Missing or ambiguous notebook chunk: ", label)
    end <- which(lines == "```" & seq_along(lines) > start)[1]
    if (is.na(end)) stop("Unclosed notebook chunk: ", label)
    lines[seq.int(start + 1L, end - 1L)]
  }
  csv <- readLines("data/indian_liver_patient.csv", warn = FALSE)
  expected <- paste0('course_csv <- I("', paste(csv, collapse = "\n"), '")')
  if (!identical(paste(chunk("course-data"), collapse = "\n"), expected))
    stop("The embedded notebook dataset differs from the course CSV.")
  modules <- c("data_preprocessing", "plotting_functions", "exploratory_analysis",
               "statistical_analysis", "hypothesis_testing", "simulation")
  for (module in modules) {
    src <- readLines(file.path("R", paste0(module, ".R")), encoding = "UTF-8")
    # The file export helper is only used by the full project build.
    if (module == "plotting_functions") src <- src[seq_len(grep("^save_chart <-", src)[1] - 1L)]
    embedded <- chunk(paste0(gsub("_", "-", module), "-functions"))
    if (!identical(parse(text = src, keep.source = FALSE), parse(text = embedded, keep.source = FALSE)))
      stop("The standalone notebook is out of sync with R/", module, ".R")
  }
  invisible(TRUE)
}
