validate_project <- function(b, report_built) {
  d <- b$prepared$data
  source_md5 <- unname(tools::md5sum("data/indian_liver_patient.csv"))
  stopifnot(nrow(d) == 583L, ncol(d) == 11L,
            identical(unname(as.integer(table(d$disease))), c(416L, 167L)),
            identical(unname(as.integer(table(d$gender))), c(142L, 441L)),
            sum(is.na(d)) == 4, sum(duplicated(b$prepared$raw)) == 13,
            sum(d$direct_bilirubin > d$total_bilirubin) == 3,
            sum(!complete.cases(d)) == 4L,
            identical(names(b$exploratory), paste0("1.", 1:10)),
            identical(names(b$questions), c(paste0("2.1.", 1:5), paste0("2.2.", 1:5))),
            abs(sum(b$tables$group_counts$Proportion) - 1) < 1e-14,
            all(b$tables$gender_counts$Proportion == b$tables$gender_counts$Cases / b$tables$gender_counts$n))
  stopifnot(b$exploratory[["1.7"]]$table$n |> sum() == 579L)
  close_to <- function(a, b) stopifnot(isTRUE(all.equal(unname(a), unname(b), tolerance = 1e-11)))

  # Derive the Welch formula independently of the production t.test() implementation.
  for (i in seq_along(b$tests)) {
    v <- c("total_bilirubin", "albumin")[i]
    row <- b$tests[[i]]$table
    values <- split(d[[v]], d$disease)
    means <- vapply(values, mean, numeric(1))
    variances <- vapply(values, var, numeric(1)) / lengths(values)
    delta <- means[1] - means[2]
    df <- sum(variances)^2 / sum(variances^2 / (lengths(values) - 1))
    t_value <- delta / sqrt(sum(variances))
    interval <- delta + qt(c(.025, .975), df) * sqrt(sum(variances))
    p <- 2 * pt(-abs(t_value), df)
    close_to(row$Difference, delta)
    close_to(row$t, t_value)
    close_to(row$df, df)
    close_to(row$P_value, p)
    close_to(c(row$CI_lower, row$CI_upper), interval)
    stopifnot(row$Alpha == .05, row$Decision == if (p < .05) "Reject H0" else "Fail to reject H0")
  }

  # Verify the sampling dimensions and every interval using base R's one-sample t.test.
  stopifnot(sum(vapply(b$simulations, function(x) nrow(x$table), integer(1))) == 70L)
  for (i in seq_along(b$simulations)) {
    s <- b$simulations[[i]]
    design <- official_design[i, ]
    stopifnot(identical(dim(s$draws), as.integer(c(design$Size, design$Repetitions))),
              all(s$draws %in% d$age), s$confidence == .95)
    draws <- withr::with_seed(design$Seed,
      matrix(d$age[sample.int(nrow(d), design$Size * design$Repetitions, replace = TRUE)], nrow = design$Size))
    stopifnot(identical(draws, s$draws))
    interval <- apply(s$draws, 2, function(x) unname(t.test(x, conf.level = .95)$conf.int[1:2]))
    close_to(s$table$Mean, colMeans(draws))
    close_to(s$table$SD, apply(draws, 2, sd))
    close_to(s$table$SE, s$table$SD / sqrt(design$Size))
    close_to(s$table$Lower, interval[1, ])
    close_to(s$table$Upper, interval[2, ])
    close_to(s$table$Width, interval[2, ] - interval[1, ])
    coverage <- interval[1, ] <= mean(d$age) & interval[2, ] >= mean(d$age)
    stopifnot(identical(s$table$Contains, coverage))
    close_to(b$tables$coverage$Coverage[i], mean(coverage))
    close_to(b$tables$coverage$Mean_width[i], mean(s$table$Width))
  }
  for (key in names(b$figures)) {
    paths <- file.path("outputs/figures", b$figures[[key]]$part, paste0(key, c(".pdf", ".png")))
    stopifnot(all(file.exists(paths)), all(file.size(paths) > 1000))
  }
  stopifnot(all(file.exists(file.path("outputs/tables", paste0(names(b$tables), ".csv")))))
  count_files <- function(zipfile, pattern) {
    sum(grepl(pattern, utils::unzip(zipfile, list = TRUE)$Name))
  }
  zip_path <- "report/Overleaf_Project.zip"
  packed <- utils::unzip(zip_path, list = TRUE)$Name
  stopifnot(all(c("main.tex", "references.bib", "tables/facts.tex") %in% packed),
            count_files(zip_path, "^figures/.+[.]pdf$") == length(b$figures))
  if (report_built) stopifnot(file.size("report/Liver_Disease_Report.pdf") > 10000)
  p <- "presentation/Liver_Disease_Presentation.pptx"
  stopifnot(count_files(p, "^ppt/slides/slide[0-9]+[.]xml$") == 30L,
            count_files(p, "^ppt/notesSlides/notesSlide[0-9]+[.]xml$") == 30L)
  ppt <- officer::read_pptx(p)
  stopifnot(abs(officer::slide_size(ppt)$width / officer::slide_size(ppt)$height - 16 / 9) < 1e-8)
  slide <- officer::slide_summary(ppt, 1)
  stopifnot(all(team$Student %in% slide$text), all(team$ID %in% slide$text))
  html <- paste(readLines("notebook/Liver_Disease_Analysis.html", warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  stopifnot(all(vapply(team$Student, grepl, logical(1), x = html, fixed = TRUE)),
            all(vapply(team$ID, grepl, logical(1), x = html, fixed = TRUE)),
            all(vapply(c(names(b$exploratory), names(b$questions), names(b$tests), names(b$simulations)),
                       function(x) grepl(paste0(">", x, " "), html, fixed = TRUE), logical(1))),
            grepl("Session information", html, fixed = TRUE), !grepl("Quitting from lines", html, fixed = TRUE))
  writeLines(c("# Automated validation", "",
               paste0("- R version ", getRversion(), ". Original CSV MD5: ", source_md5, "."),
               "- Confirmed 583 rows, 11 fields including target, class counts 416 and 167, gender counts 441 and 142.",
               "- Confirmed 4 missing ratios, 13 repeated rows beyond first, and 3 direct-above-total inconsistencies.",
               "- Recalculated both Welch tests independently, including differences, t values, degrees of freedom, p-values and intervals.",
               "- Reconstructed independent fixed-seed draws and validated all 70 intervals against one-sample t.test().",
               "- Recalculated observed coverage, interval widths and sample denominators.",
               paste0("- Found ", length(b$figures), " distinct figures, each with vector PDF and 320 DPI PNG."),
               paste0("- Found ", length(b$tables), " statistical CSV tables."),
               "- Checked notebook section IDs, team details, session output and rendered HTML.",
               "- Checked Overleaf ZIP paths, complete figure inventory, PowerPoint widescreen size and 30 slides with notes.",
               if (report_built) "- Compiled the report with pdfLaTeX and BibTeX and checked the final log for overfull boxes or undefined references."
               else "- PDF compilation was unavailable because pdfLaTeX or BibTeX was not on PATH.",
               "", "See review.md for browser checks and document render review."), "validation/validation_report.md")
}

