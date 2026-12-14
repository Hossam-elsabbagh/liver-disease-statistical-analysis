library(officer)
library(flextable)

wide_template <- function() {
  base <- tempfile(fileext = ".pptx")
  folder <- tempfile()
  dir.create(folder)
  print(read_pptx(), target = base)
  utils::unzip(base, exdir = folder)
  file <- file.path(folder, "ppt/presentation.xml")
  x <- xml2::read_xml(file)
  size <- xml2::xml_find_first(x, ".//p:sldSz")
  xml2::xml_set_attrs(size, c(cx = "12192000", cy = "6858000", type = "screen16x9"))
  xml2::write_xml(x, file)
  template <- tempfile(fileext = ".pptx")
  zip::zipr(template, list.files(folder, all.files = TRUE, no.. = TRUE),
            root = folder, include_directories = FALSE, mode = "mirror")
  template
}

write_presentation <- function(b) {
  d <- b$prepared$data
  a <- b$prepared$audit
  e <- b$exploratory
  q <- b$questions
  t <- b$tests
  c <- b$tables$coverage
  filename <- function(key) file.path("outputs/figures", b$figures[[key]]$part, paste0(key, ".png"))
  W <- 13 + 1/3
  H <- 7.5
  bg <- "#F5F8FB"
  navy <- "#132C43"
  dark_text <- "#173049"
  muted <- "#49637A"
  teal <- "#087E81"
  pale <- "#D8F0EF"
  font <- "Arial"
  ppt <- read_pptx(wide_template())
  stopifnot(abs(slide_size(ppt)$width / slide_size(ppt)$height - 16 / 9) < 1e-8)
  notes <- list()
  titles <- character()
  page <- 0
  put <- function(content, left, top, width, height, size = 18, color = dark_text,
                  bold = FALSE, box = NULL, name = "Text") {
    paragraphs <- strsplit(content, "\n", fixed = TRUE)[[1]]
    text <- lapply(paragraphs, function(line)
      fpar(ftext(line, fp_text(font.family = font, font.size = size, color = color, bold = bold)),
           fp_p = fp_par(text.align = "left", padding = 0, line_spacing = 1)))
    ppt <<- ph_with(ppt, do.call(block_list, text),
                   location = ph_location(left, top, width, height, bg = box, newlabel = name))
  }
  panel <- function(left, top, width, height, fill) {
    shape <- rvg::dml(code = grid::grid.rect(gp = grid::gpar(fill = fill, col = NA)))
    ppt <<- ph_with(ppt, shape, location = ph_location(left, top, width, height, newlabel = "Panel"))
  }
  image <- function(path, left, top, width, height, name = "Chart") {
    ppt <<- ph_with(ppt, external_img(path, alt = name),
                   location = ph_location(left, top, width, height, newlabel = name), use_loc_size = TRUE)
  }
  slide <- function(section, title, note, subtitle = NULL, cover = FALSE) {
    page <<- page + 1
    ppt <<- add_slide(ppt, layout = "Blank", master = "Office Theme")
    panel(0, 0, W, H, if (cover) navy else bg)
    if (!cover) {
      put(toupper(section), .46, .31, 11.9, .29, 11, teal, TRUE, name = "Section")
      put(title, .46, .7, 12.3, .65, 31, navy, TRUE, name = "Title")
      if (!is.null(subtitle)) put(subtitle, .47, 1.39, 12.24, .54, 15, muted, name = "Subtitle")
      panel(.49, 6.98, 12.32, .02, "#CCDCE7")
      put("DSAI 307   /   ZEWAIL CITY   /   FALL 2026", .48, 7.10, 11.3, .22, 9, muted, TRUE, name = "Footer")
      put(sprintf("%02d", page), 12.3, 7.10, .50, .22, 10, teal, TRUE, name = "Slide number")
    }
    titles <<- c(titles, title)
    notes[[page]] <<- note
    ppt <<- set_notes(ppt, value = c(note, paste("Data source:", dataset_url)), location = notes_location_type("body"))
  }
  stats <- function(items) {
    for (i in seq_along(items)) {
      left <- .52 + (i - 1) * 4.17
      panel(left, 2.16, 3.96, 2.21, "#E1F0F1")
      put(names(items)[i], left + .18, 2.40, 3.59, .4, 15, teal, TRUE)
      put(unname(items[i]), left + .18, 3.08, 3.59, .62, 29, navy, TRUE)
    }
  }
  lines <- function(items, top = 2.18) {
    for (i in seq_along(items)) {
      put(names(items)[i], .51, top, 2.67, .44, 17, teal, TRUE)
      put(unname(items[i]), 3.25, top, 9.54, .72, 18, dark_text)
      top <- top + 1.00
    }
  }
  chart <- function(key, label, detail, secondary = NULL) {
    image(filename(key), .53, 2.07, 8.08, 4.47, key)
    panel(8.93, 2.08, 3.81, 4.42, pale)
    put(label, 9.15, 2.30, 3.32, .77, 20, teal, TRUE)
    put(detail, 9.15, 3.24, 3.31, 2.12, 17, navy)
    if (!is.null(secondary)) put(secondary, 9.15, 5.48, 3.31, .73, 12, muted)
  }
  two <- function(keys, takeaway) {
    image(filename(keys[1]), .52, 2.15, 6.02, 3.33, keys[1])
    image(filename(keys[2]), 6.78, 2.15, 6.02, 3.33, keys[2])
    put(takeaway, .58, 5.78, 12.15, .89, 18, navy)
  }
  native_table <- function(x, top = 2.15) {
    ft <- flextable(x) |> theme_booktabs() |>
      font(fontname = font, part = "all") |> fontsize(size = 16, part = "all") |>
      padding(padding.top = 9, padding.bottom = 9, part = "all") |>
      bg(bg = navy, part = "header") |> color(color = "white", part = "header")
    ft <- width(ft, width = 11.8 / ncol(x))
    ppt <<- ph_with(ppt, ft, location = ph_location(.63, top, 11.8, 2.3, newlabel = "Editable results table"))
  }

  slide("", project_title, "Introduce the team and scope. We study an observational sample with descriptive statistics, Welch mean comparisons and an Age interval simulation.", cover = TRUE)
  put("ZEWAIL CITY   /   DSAI 307", .7, .59, 8, .4, 15, "#9DE2E1", TRUE)
  put("Liver Disease in\nRoutine Blood Tests", .68, 1.62, 10.9, 1.78, 43, "#FFFFFF", TRUE, name = "Title")
  put("Indian Liver Patient Dataset   |   Statistical Inference   |   Fall 2026", .73, 3.72, 12, .45, 17, "#C9E7F0")
  panel(.74, 4.54, 11.87, .03, "#528795")
  for (i in seq_len(nrow(team))) {
    left <- .73 + ((i - 1) %% 2) * 6.25
    top <- 4.94 + floor((i - 1) / 2) * .93
    put(team$Student[i], left, top, 5.88, .35, 18, "#FFFFFF", TRUE)
    put(team$ID[i], left, top + .39, 5.88, .35, 14, "#9DE2E1")
  }

  slide("Background", "What changes across recorded disease status?",
        paste("Situate the study in routine blood markers. Lead with the results.", t[["3.1"]]$result, t[["3.2"]]$result),
        "A regional sample from northeast Andhra Pradesh, India")
  stats(c("PATIENT RECORDS" = nrow(d), "MEAN BILIRUBIN DIFFERENCE" = paste0("+", fmt(t[["3.1"]]$table$Difference), " mg/dL"),
          "MEAN ALBUMIN DIFFERENCE" = paste0(fmt(t[["3.2"]]$table$Difference), " g/dL")))
  put("Differences use liver disease minus no liver disease.", .55, 5.06, 12.02, .72, 20)

  slide("Objectives", "Description, inference and simulation",
        "Walk the audience through the three parts of the argument. Explain that the profile groupings summarize patterns in the available records.")
  lines(c("Describe" = "Compare patient characteristics and lab measurements by recorded liver disease status.",
          "Test" = "Estimate the difference in group means for total bilirubin and albumin using Welch tests.",
          "Simulate" = "Compare Age interval width and empirical coverage across 70 independent draws.",
          "Demonstrate" = "Use the Shiny dashboard to inspect data and replay the interval construction."))

  slide("Dataset", "Eleven columns from 583 records",
        "UCI reports 416 disease labels and 167 no-disease labels. The class counts match raw codes 1 and 2. Reported ages above 89 are listed as 90.",
        "Ten features and one expert-labeled outcome")
  lines(c("Demographics" = "Age and recorded gender",
          "Bilirubin" = "Total and direct bilirubin",
          "Enzymes" = "Alkaline phosphatase, ALT and AST",
          "Proteins" = "Total protein, albumin and albumin-to-globulin ratio"))

  slide("Data quality", "All 583 records were retained",
        paste("Preserve the original file. Leave four missing A/G ratios unfilled. Verify the direct-above-total pattern in a specific sensitivity analysis.",
              "Exact repeats might be distinct observations without IDs. Extremes can affect means."),
        "Available-case analysis keeps the valid observations for each task")
  aselect <- match(c("Original missing cells", "Exact repeats beyond first", "Direct bilirubin above total", "Rows excluded"), a$Measure)
  native_table(a[aselect, ])
  put("The recorded values and class counts were preserved.", .65, 5.72, 12, .55, 18, teal, TRUE)

  slide("Exploration", "Recorded liver disease accounts for 71% of rows",
        paste(e[["1.5"]]$result, "The result is a sample proportion and should not be generalized."),
        "Part 1.5  /  Share among observed records")
  chart("task_1_5", pct(b$tables$group_counts$Proportion[1]),
        paste0(b$tables$group_counts$n[1], " of ", nrow(d), " records carry the liver disease label."),
        "Denominator: all records with a disease label.")

  slide("Exploration", "The bilirubin gap is visible in both summaries",
        paste(e[["1.1"]]$result, q[["2.1.1"]]$result, "The log axis reduces visual compression. The diamond is the raw mean."),
        "Parts 1.1 and 2.1.1  /  Group distributions and ordered bilirubin bands")
  two(c("task_1_1", "task_2_1_1"), q[["2.1.1"]]$result)

  slide("Exploration", "The disease group is older on average",
        paste(e[["1.2"]]$result, "Compare the overlap and distinguish mean from median."),
        "Part 1.2  /  Age by recorded liver disease")
  g <- e[["1.2"]]$table
  chart("task_1_2", "Mean age", paste0(fmt(g$mean[1], 1), " years with disease\n", fmt(g$mean[2], 1), " years without disease"),
        "Within-group age variation is substantial.")

  slide("Exploration", "ALT and alkaline phosphatase are right-skewed",
        paste(e[["1.3"]]$result, q[["2.2.4"]]$result, "The log display retains the extreme values."),
        "Parts 1.3 and 2.2.4  /  Enzyme distributions by disease status")
  two(c("task_1_3", "task_2_2_4"), "Mean and median can tell different stories when a few enzyme measurements are high.")

  slide("Exploration", "Mean albumin is lower in the disease group",
        paste(e[["1.4"]]$result, e[["1.6"]]$result, "Discuss the distribution of albumin across the whole dataset."),
        "Parts 1.4 and 1.6  /  Group contrast and pooled distribution")
  two(c("task_1_4", "task_1_6"), "The two groups overlap, even though the group averages differ.")

  slide("Exploration", "The recorded disease share is higher among men",
        paste(q[["2.1.3"]]$result, "Use 441 and 142 as within-gender denominators. Mention selection and case-mix differences."),
        "Parts 1.8 and 2.1.3  /  Unadjusted, within-gender percentages")
  chart("task_1_8", "Within each gender",
        paste0(pct(b$tables$gender_counts$Proportion[2]), " among men\n", pct(b$tables$gender_counts$Proportion[1]), " among women"),
        "Selection and clinical factors may account for some of the difference.")

  slide("Associations", "Enzyme pairs illustrate monotonic association",
        paste(e[["1.9"]]$result, q[["2.1.2"]]$result, "Spearman rho uses ranks and is easier to interpret with skew and extreme values."),
        "Parts 1.9 and 2.1.2  /  Log-scaled scatter plots with complete pairs")
  two(c("task_1_9", "task_2_1_2"), "ALT and AST track more closely than direct bilirubin and alkaline phosphatase.")

  slide("Additional questions", "Age, proteins and enzyme distributions",
        paste(q[["2.2.1"]]$result, q[["2.2.2"]]$result, "The appendix covers AST by gender and liver disease by age and gender."),
        "Parts 2.2.1 and 2.2.2  /  Spearman correlations")
  two(c("task_2_2_1", "task_2_2_2"), "Albumin contributes to total protein, so the protein relationship has a part-whole component.")

  slide("Multivariable description", "Bilirubin, ALT and albumin define four profiles",
        paste(q[["2.1.5"]]$method, q[["2.1.5"]]$result, "These cutoffs are the medians of the supplied sample."),
        "Part 2.1.5  /  Groups defined using sample medians")
  profile <- q[["2.1.5"]]$table
  chart("task_2_1_5", "Joint pattern",
        paste0(pct(tail(profile$Proportion, 1)), " recorded liver disease in the high TB + ALT and lower albumin profile."),
        "The cutoffs are sample summaries for comparison.")

  slide("Hypothesis testing", "Welch compares two independent-group means",
        "State the hypotheses and group order. Separate variance estimates address the marked bilirubin SD difference. Large groups support approximate t inference. Unknown patient IDs limit the independence check.",
        "Two-sided alternative with a 5% per-test significance level")
  lines(c("Contrast" = "Mean in the liver disease group minus mean in the no-disease group",
          "H0" = "The population mean difference is zero",
          "H1" = "The population mean difference differs from zero",
          "Decision" = "Reject H0 when p < 0.05"))

  for (id in names(t)) {
    result <- t[[id]]
    row <- result$table
    slide("Hypothesis testing", paste(row$Measure, "mean differs across the two groups"),
          paste(result$result, result$interpretation, "The shaded rejection and p-value regions are from the Welch reference t curve."),
          paste("Part", id, " /  Two-sided Welch test, alpha = 0.05"))
    chart(figure_key(id), paste0(if (row$Difference > 0) "+" else "", fmt(row$Difference, 3)),
          paste0("95% CI ", fmt(row$CI_lower, 3), " to ", fmt(row$CI_upper, 3), "\n\np = ", p_display(row$P_value)),
          paste0(row$Decision, " in this sample."))
  }

  slide("Confidence intervals", "A known empirical mean anchors the simulation",
        paste("Use all valid Age records as the population, then draw with replacement.", "Each draw estimates its own SD and uses a Student t critical value. Population mean:", fmt(c$Population_mean[1], 3), "years."),
        "Student's t method  /  Age sampled independently with replacement")
  chart("age_population", paste0(fmt(c$Population_mean[1], 2), " years"),
        "Compute the sample mean, the standard error and the 95% interval. Check whether it covers the benchmark.",
        "The benchmark uses all valid ages.")

  slide("Confidence intervals", "Seventy intervals across three experiments",
        paste(apply(c, 1, function(x) paste(x[1], "covered", x[4], "of", x[3])), collapse = ". "),
        "Parts 4.1 to 4.3  /  Fixed seeds and 95% nominal confidence")
  native_table(data.frame(Experiment = c$Experiment, "Size per draw" = c$Size, Draws = c$Repetitions,
                          Covered = paste0(c$Covered, "/", c$Repetitions), Coverage = pct(c$Coverage),
                          check.names = FALSE))
  put("Each draw has its own standard deviation, mean and confidence interval.", .65, 5.81, 12, .65, 18, navy)

  slide("Confidence intervals", "Bigger draws give narrower intervals",
        paste("Observed coverage:", paste(pct(c$Coverage), collapse = ", "), "in experiment order.",
              "The observed coverage difference is not guaranteed by larger n. Explain the square-root relationship."),
        "Interval width and observed coverage answer different questions")
  two(c("interval_width", "coverage"),
      sprintf("Mean width was %s years at n = 100 versus %s years at n = 15.",
              fmt(c$Mean_width[2]), fmt(c$Mean_width[1])))

  slide("Live demonstration", "Follow the next confidence interval",
        "Open the Confidence Interval Laboratory, apply official preset 4.1, advance one sample, then play and pause. Show the sample values, interval endpoints and running coverage.",
        "Shiny  /  Confidence Interval Laboratory")
  shot <- "presentation/dashboard_screenshot.png"
  if (file.exists(shot)) {
    png_file <- file(shot, "rb")
    seek(png_file, where = 16)
    pixels <- readBin(png_file, integer(), n = 2, size = 4, endian = "big")
    close(png_file)
    display_width <- min(9, 4.78 * pixels[1] / pixels[2])
    display_height <- display_width * pixels[2] / pixels[1]
    image(shot, .63, 1.97, display_width, display_height, "Shiny dashboard screenshot")
    put("1. Apply preset 4.1\n\n2. Step through one draw\n\n3. Play, pause and compare", 10.03, 2.45, 2.76, 3.7, 15, navy)
  } else {
    chart("task_4_1", "Demo sequence", "Apply preset 4.1. Advance one draw. Show the interval and its effect on the running coverage.")
  }

  slide("Key findings", "Bilirubin, albumin and uncertainty",
        "Summarize the direction and precision of the two mean contrasts. The correlations and profiles are descriptive. Tie the simulation to repeated-sampling interpretation.")
  lines(c("Bilirubin" = paste0("Mean difference +", fmt(t[["3.1"]]$table$Difference, 3), " mg/dL."),
          "Albumin" = paste0("Mean difference ", fmt(t[["3.2"]]$table$Difference, 3), " g/dL."),
          "Precision" = paste0("The n=100 intervals averaged ", fmt(c$Mean_width[2]), " years in width."),
          "Coverage" = "Observed coverage varied across the three sets of draws."))

  slide("Challenges and limitations", "Interpret the results within the sample",
        "Explain that disease status can reflect the same markers analyzed. Describe selection bias, potential confounding, unknown repeat records, missing ratios and the lack of a causal interpretation.")
  lines(c("Selection" = "Regional patient records with unequal outcome and gender counts.",
          "Dependence" = "Patient IDs and collection dates are unavailable.",
          "Measurement" = "Missing ratios, cross-field anomalies and some very high laboratory values.",
          "Scope" = "Associations are unadjusted. Multiple exploratory comparisons may be unstable."))

  slide("Conclusion", "Averages differ while distributions overlap",
        "Close by distinguishing significant group mean differences from individual diagnostic utility. The simulation makes the behavior of a confidence interval visible.")
  put("The lab markers support group-level comparisons.", .68, 2.51, 11.9, .68, 30, navy, TRUE)
  put("The sampling experiments show what a confidence interval procedure does under repeated draws.", .71, 3.68, 11.5, 1.43, 23, muted)

  slide("Discussion", "Questions and discussion",
        "Invite questions about choice of Welch over pooled t or Z, sample selection, and why observed coverage can be above or below 95%. Use the appendix to pull up the relevant chart.",
        "Zewail City  /  DSAI 307 Statistical Inference")
  lines(c("Methods" = "Why Welch inference and Spearman correlation?",
          "Evidence" = "How do missing ratios and repeated rows affect the findings?",
          "Simulation" = "Why can interval width improve without a guaranteed coverage increase?"))

  slide("Appendix", "Albumin-to-globulin ratio and age trends",
        paste(e[["1.7"]]$result, e[["1.10"]]$result, "Four missing A/G ratios affect that task only."),
        "Parts 1.7 and 1.10")
  two(c("task_1_7", "task_1_10"), "The ratio uses available records. Age-albumin trends are estimated separately by disease group.")

  slide("Appendix", "Age trends and subgroup comparisons",
        paste(q[["2.1.4"]]$result, q[["2.2.5"]]$result, "Discuss small cells and unadjusted comparisons."),
        "Parts 2.1.4 and 2.2.5")
  two(c("task_2_1_4", "task_2_2_5"), "Reported age and gender strata help describe the sample and its imbalance.")

  slide("Appendix", "AST by recorded gender",
        paste(q[["2.2.3"]]$result, "Discuss the long tails and why the box-plot diamond and median can diverge."),
        "Part 2.2.3")
  g <- q[["2.2.3"]]$table
  chart("task_2_2_3", "Median AST", paste0(fmt(g$median[1], 0), " U/L among women\n", fmt(g$median[2], 0), " U/L among men"),
        "Both distributions contain extreme enzyme values.")

  slide("Appendix", "Intervals for draws of 15 and 100",
        "Compare the same vertical reference mean against both sets of intervals. Use the numeric mean-width comparison on slide 20.",
        "Parts 4.1 and 4.2")
  two(c("task_4_1", "task_4_2"),
      paste0("n=15: ", c$Covered[1], "/", c$Repetitions[1], " cover the mean. n=100: ", c$Covered[2], "/", c$Repetitions[2], " cover the mean."))

  slide("Appendix", "Intervals for draws of 10 and sample means",
        "Point out the two missed intervals at n=10 and compare the center and spread of the sample means across all designs.",
        "Part 4.3 and the sampling distribution of mean Age")
  two(c("task_4_3", "sample_means"),
      paste0(c$Covered[3], " of ", c$Repetitions[3], " intervals cover the benchmark at n=10."))

  print(ppt, target = "presentation/Liver_Disease_Presentation.pptx")
  presenters <- c(rep(team$Student[1], 6), rep(team$Student[2], 8),
                  rep(team$Student[3], 6), rep(team$Student[4], 5), rep("Team", 5))
  blocks <- unlist(lapply(seq_along(titles), function(i) {
    c(sprintf("## %02d %s", i, titles[i]), "", paste0("**Presenter** ", presenters[i]), "", notes[[i]], "")
  }))
  writeLines(c("# Speaker notes", "", "Allow roughly 12-15 minutes for the main talk and live demonstration.",
               "Slides 26-30 are discussion backup. Alternate speakers at slides 7, 15 and 21.",
               "", blocks, paste0("Source: ", dataset_url)), "presentation/Speaker_Notes.md", useBytes = TRUE)
  invisible(length(titles))
}



