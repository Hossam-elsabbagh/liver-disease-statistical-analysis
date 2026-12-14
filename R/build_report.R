tex <- function(x) {
  escape <- c("&" = "\\&", "%" = "\\%", "$" = "\\$", "#" = "\\#", "_" = "\\_",
              "{" = "\\{", "}" = "\\}", "~" = "\\textasciitilde{}", "^" = "\\textasciicircum{}",
              "\\" = "\\textbackslash{}", "<" = "\\textless{}", ">" = "\\textgreater{}",
              "\n" = " ")
  vapply(as.character(x), function(s) {
    if (is.na(s)) return("--")
    chars <- strsplit(s, "", fixed = TRUE)[[1]]
    use <- chars %in% names(escape)
    chars[use] <- unname(escape[chars[use]])
    paste0(chars, collapse = "")
  }, "", USE.NAMES = FALSE)
}
write_tex <- function(lines, name) writeLines(lines, file.path("report/tables", paste0(name, ".tex")), useBytes = TRUE)
tex_rows <- function(table) {
  result <- lapply(table, function(x) {
    if (is.double(x)) {
      small <- is.finite(x) & abs(x) < .001 & x != 0
      parsed <- fmt(x, 3)
      parsed[small] <- formatC(x[small], format = "e", digits = 2)
      parsed[is.na(x)] <- NA_character_
      tex(parsed)
    } else tex(x)
  })
  apply(as.data.frame(result, check.names = FALSE), 1, function(x) paste0(paste(x, collapse = " & "), " \\\\"))
}
tex_table <- function(data, caption, columns = NULL) {
  if (is.null(columns)) columns <- paste0("X", strrep("r", ncol(data) - 1))
  c("\\begin{table}[H]", "\\sffamily\\footnotesize", paste0("\\caption{", tex(caption), "}"),
    paste0("\\begin{tabularx}{\\linewidth}{@{}", columns, "@{}}"), "\\toprule",
    paste0(paste(tex(gsub("_", " ", names(data))), collapse = " & "), " \\\\"),
    "\\midrule", tex_rows(data), "\\bottomrule", "\\end{tabularx}", "\\end{table}")
}
tex_figure <- function(name, caption, width = ".84") {
  c("\\begin{figure}[H]", "\\centering",
    paste0("\\includegraphics[width=", width, "\\linewidth]{figures/", name, ".pdf}"),
    paste0("\\caption{", tex(caption), "}"), "\\end{figure}")
}
report_finding <- function(x) {
  c("\\Needspace{.46\\textheight}", paste0("\\subsection{", tex(paste(x$id, x$title)), "}"),
    tex(x$method), "", tex(x$result), "",
    if (!is.null(x$limitation)) tex(x$limitation),
    tex_figure(figure_key(x$id), x$rationale))
}
build_report_assets <- function(b) {
  tables <- b$tables
  write_tex(c(
    paste0("\\newcommand{\\PatientCount}{", nrow(b$prepared$data), "}"),
    paste0("\\newcommand{\\DiseasePercent}{", tex(pct(tables$group_counts$Proportion[1])), "}"),
    paste0("\\newcommand{\\AgeMean}{", fmt(mean(b$prepared$data$age, na.rm = TRUE), 3), "}"),
    paste0("\\newcommand{\\BilirubinDiff}{", fmt(b$tests[["3.1"]]$table$Difference, 3), " mg/dL}"),
    paste0("\\newcommand{\\AlbuminDiff}{", fmt(b$tests[["3.2"]]$table$Difference, 3), " g/dL}")), "facts")
  write_tex(tex_rows(team), "team")
  write_tex(c(tex_table(dictionary[c("Variable", "Description", "Units", "Type")],
                        "ILPD data dictionary", "p{.17\\linewidth}Xll"),
              tex(unit_note)), "dictionary")
  write_tex(tex_table(tables$data_audit, "Dataset audit and record retention"), "audit")
  write_tex(tex_table(tables$missing_values, "Missing cells and invalid-value recoding by variable"), "missing")
  write_tex(tex_table(tables$descriptive_statistics[c("Variable", "n", "mean", "median", "sd", "min", "max", "IQR_flags")],
                     "Descriptive statistics and candidate extremes"), "descriptive")
  write_tex(c(tex_table(tables$group_counts, "Recorded disease distribution"),
              tex_table(tables$gender_counts, "Within-gender disease counts and proportions"),
              unlist(lapply(b$exploratory, report_finding), use.names = FALSE)), "exploratory")
  write_tex(c(unlist(lapply(b$questions, report_finding), use.names = FALSE),
              tex_table(transform(b$questions[["2.1.5"]]$table, Group = gsub("\n", " ", Group)),
                        "Record counts and medians by disjoint laboratory profile")), "questions")
  write_tex(unlist(lapply(names(b$tests), function(id) {
    x <- b$tests[[id]]
    row <- x$table
    cols <- c("n_A", "n_B", "Mean_A", "Mean_B", "SD_A", "SD_B", "Difference", "t", "df",
              "P_value", "CI_lower", "CI_upper", "Critical_left", "Critical_right")
    summary <- data.frame(Measure = c("n, liver disease", "n, no liver disease", "Mean, liver disease",
                                      "Mean, no liver disease", "SD, liver disease", "SD, no liver disease",
                                      "Difference in means", "Observed t", "Welch degrees of freedom",
                                      "Two-sided p-value", "95% CI lower", "95% CI upper",
                                      "Lower critical t", "Upper critical t"),
                          Value = unname(unlist(row[cols])))
    c(paste0("\\subsection{", id, " ", tex(row$Measure), "}"),
      tex_table(summary, paste("Welch two-sample t-test for", tolower(row$Measure))),
      tex(x$result), tex(x$interpretation),
      tex_figure(figure_key(id), "Welch null reference distribution. The dashed lines identify the 5% rejection boundaries. The solid blue line marks the test statistic and blue shading identifies p-value tails."),
      tex_table(x$sensitivity, "Sensitivity to repeat records and an alternative rank-based comparison"))
  }), use.names = FALSE), "tests")
  stats <- tables$coverage
  write_tex(c(
    tex_table(stats[c("Experiment", "Size", "Repetitions", "Covered", "Coverage", "Mean_width", "Seed")],
              "Observed Age interval coverage, mean width in years, and fixed seeds", "Xrrrrrr"),
    paste0("Observed coverage at sample sizes ",
           tex(paste(stats$Size, collapse = ", ")), " was ",
           tex(paste(pct(stats$Coverage), collapse = ", ")), ", respectively. Mean widths were ",
           tex(paste(fmt(stats$Mean_width), collapse = ", ")), " years. The \\(s/\\sqrt{n}\\) term and smaller critical \\(t\\) at larger \\(n\\) contribute to narrower intervals."),
    unlist(lapply(seq_len(nrow(stats)), function(i) c(
      paste0("\\subsection{", stats$Experiment[i], " Samples of size ", stats$Size[i], "}"),
      tex_figure(figure_key(stats$Experiment[i]), sprintf("%d of %d intervals cover the empirical mean. Teal segments cover the mean and rust segments miss it. Points are sample means.",
                                                          stats$Covered[i], stats$Repetitions[i]))))),
    tex_figure("coverage", "Observed coverage compared with the nominal 95% confidence level."),
    tex_figure("interval_width", "The mean interval width declines as sample size increases in these experiments."),
    tex_figure("sample_means", "Sample means cluster more tightly around the empirical mean at larger sample sizes.")), "simulation")
  key <- c(b$exploratory[["1.5"]]$result, b$exploratory[["1.9"]]$result,
           b$questions[["2.1.1"]]$result, b$questions[["2.1.3"]]$result,
           b$tests[["3.1"]]$result, b$tests[["3.2"]]$result)
  write_tex(tex_table(data.frame(Finding = key), "Summary of major statistical findings", "X"), "key_findings")
  write_tex(c("\\begin{itemize}", paste0("\\item ", tex(limitations)), "\\end{itemize}"), "limitations")
  write_tex(c(tex_figure("missing_audit", "Missing field counts are concentrated in the albumin-to-globulin ratio."),
              tex_figure("task_3_1_groups", "Total bilirubin box plots and arithmetic means complement the Welch result."),
              tex_figure("task_3_2_groups", "Albumin box plots and arithmetic means complement the Welch result."),
              tex_figure("age_population", "The source distribution of empirical Ages used for sampling."),
              tex_table(stats[c("Experiment", "Mean_of_means", "SD_of_means", "Population_mean")],
                        "Sample mean distributions and empirical benchmark in years")), "supplement")
}
build_report <- function(bundle) {
  build_report_assets(bundle)
  zip::zipr(file.path(getwd(), "report/Overleaf_Project.zip"), c("main.tex", "references.bib", "figures", "tables"),
            root = "report", mode = "mirror")
  bin <- Sys.which(c("pdflatex", "bibtex"))
  if (any(bin == "")) {
    warning("PDFLaTeX and BibTeX are needed to compile the report. The Overleaf ZIP is available.")
    return(FALSE)
  }
  work <- tempfile("ilpd-latex-")
  dir.create(work)
  stopifnot(all(file.copy(file.path("report", c("main.tex", "references.bib", "figures", "tables")),
                          work, recursive = TRUE)))
  from <- setwd(work)
  on.exit(setwd(from), add = TRUE)
  args <- c("-interaction=nonstopmode", "-halt-on-error", "-jobname=Liver_Disease_Report", "main.tex")
  for (step in c("tex", "bib", "tex", "tex")) {
    run <- if (step == "tex") system2(bin[["pdflatex"]], args, stdout = TRUE, stderr = TRUE) else
      system2(bin[["bibtex"]], "Liver_Disease_Report", stdout = TRUE, stderr = TRUE)
    if (!is.null(attr(run, "status"))) stop(paste(tail(run, 35), collapse = "\n"))
  }
  log <- readLines("Liver_Disease_Report.log", warn = FALSE)
  if (any(grepl("undefined references|LaTeX Error|Overfull", log))) {
    stop(paste(grep("undefined references|LaTeX Error|Overfull", log, value = TRUE), collapse = "\n"))
  }
  stopifnot(file.copy("Liver_Disease_Report.pdf", file.path(from, "report/Liver_Disease_Report.pdf"), overwrite = TRUE))
  TRUE
}



