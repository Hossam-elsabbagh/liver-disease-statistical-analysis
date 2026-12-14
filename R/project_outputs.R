# This file writes shared results for the report, slides and downloads.
figure_key <- function(id) paste0("task_", gsub("\\.", "_", id))
part_path <- function(id) paste0("part", substr(id, 1, 1))

build_results <- function(prepared) {
  data <- prepared$data
  exploratory <- explore(data)
  questions <- research(data)
  tests <- official_tests(data)
  simulations <- official_simulations(data)
  comparison <- simulation_comparisons(simulations)
  tables <- list(data_audit = prepared$audit, missing_values = prepared$missing,
                 data_dictionary = dictionary, descriptive_statistics = describe_all(data),
                 group_counts = disease_distribution(data), gender_counts = disease_rates(data, "gender"),
                 coverage = summarize_simulations(simulations),
                 welch_results = do.call(rbind, lapply(tests, function(x) x$table)),
                 welch_sensitivity = do.call(rbind, lapply(names(tests), function(id)
                   data.frame(Task = id, tests[[id]]$sensitivity))))
  figures <- list()
  for (x in c(exploratory, questions)) {
    key <- figure_key(x$id)
    tables[[key]] <- x$table
    figures[[key]] <- list(part = part_path(x$id), plot = x$plot)
  }
  for (id in names(tests)) {
    key <- figure_key(id)
    figures[[key]] <- list(part = "part3", plot = tests[[id]]$plot)
    figures[[paste0(key, "_groups")]] <- list(part = "part3", plot = tests[[id]]$distribution)
  }
  for (id in names(simulations)) {
    key <- figure_key(id)
    tables[[key]] <- simulations[[id]]$table
    figures[[key]] <- list(part = "part4", plot = ci_plot(simulations[[id]]))
  }
  for (key in names(comparison)) figures[[key]] <- list(part = "part4", plot = comparison[[key]])
  figures$age_population <- list(part = "part4", plot = hist_chart(data, "age", 23, "Empirical Age distribution"))
  missing <- transform(prepared$missing, Variable = reorder(Variable, Original))
  figures$missing_audit <- list(part = "preprocessing",
    plot = ggplot(missing, aes(Original, Variable)) + geom_col(fill = accent, width = .61) +
      geom_text(aes(label = Original), hjust = -.3, size = 4) + xlim(0, max(1, missing$Original) + 1) +
      chart_theme() + labs(title = "Missing values in the supplied CSV", x = "Missing cells", y = NULL))
  list(prepared = prepared, exploratory = exploratory, questions = questions, tests = tests,
       simulations = simulations, comparison = comparison, tables = tables, figures = figures)
}

write_results <- function(bundle) {
  readr::write_csv(bundle$prepared$data, "data/cleaned_data.csv", na = "")
  for (key in names(bundle$figures)) {
    exhibit <- bundle$figures[[key]]
    dir <- file.path("outputs", "figures", exhibit$part)
    dir.create(dir, recursive = TRUE, showWarnings = FALSE)
    save_chart(exhibit$plot, file.path(dir, paste0(key, ".pdf")))
    save_chart(exhibit$plot, file.path(dir, paste0(key, ".png")))
    stopifnot(file.copy(file.path(dir, paste0(key, ".pdf")), "report/figures", overwrite = TRUE))
  }
  for (key in names(bundle$tables)) {
    readr::write_csv(bundle$tables[[key]], file.path("outputs", "tables", paste0(key, ".csv")))
  }
  records <- do.call(rbind, lapply(c(bundle$exploratory, bundle$questions), function(x)
    data.frame(Task = x$id, Title = x$title, Method = x$method, Finding = x$result,
               Limit = if (is.null(x$limitation)) "" else x$limitation)))
  readr::write_csv(records, "outputs/results/findings.csv")
  key_results <- c(project_title,
                   paste0("Patients: ", nrow(bundle$prepared$data), ". Disease share: ",
                          pct(bundle$tables$group_counts$Proportion[1]), "."),
                   vapply(bundle$tests, function(x) x$result, ""),
                   apply(bundle$tables$coverage, 1, function(r) sprintf(
                     "Experiment %s: n=%s, %s/%s covered, mean width %s years.",
                     r["Experiment"], r["Size"], r["Covered"], r["Repetitions"], fmt(as.numeric(r["Mean_width"])))))
  writeLines(key_results, "outputs/results/summary.txt", useBytes = TRUE)
  zip::zipr("outputs/results/Statistical_Results.zip",
            c(list.files("outputs/tables", full.names = TRUE), "outputs/results/findings.csv",
              "outputs/results/summary.txt"), mode = "cherry-pick")
}

write_animations <- function(bundle) {
  sim <- bundle$simulations[["4.1"]]
  counts <- c(1, 5, 12, nrow(sim$table))
  if (!requireNamespace("gifski", quietly = TRUE)) return(invisible(FALSE))
  # Numbering keeps bitmap sequence in statistical order.
  gif <- function(counts, plot, name, delay) {
    frames <- file.path(tempdir(), sprintf("dsai-frame-%03d.png", seq_along(counts)))
    for (i in seq_along(counts)) {
      save_chart(plot(counts[i]), frames[i], width = 2.8, height = 1.65)
    }
    gifski::gifski(frames, paste0("outputs/animations/", name, ".gif"),
                   width = 896, height = 528, delay = delay, loop = TRUE, progress = FALSE)
    unlink(frames)
  }
  # Render GIFs on a wide canvas using the same designs as the vector exports.
  preview <- function(p) p + theme(text = element_text(size = 5.5),
    plot.title = element_text(size = 6.1), plot.subtitle = element_text(size = 4.0),
    axis.text = element_text(size = 3.4), legend.text = element_text(size = 3.25),
    legend.key.size = grid::unit(.105, "in"), plot.margin = margin(3, 4, 3, 4))
  gif(counts, function(i) {
    t <- head(sim$table, i)
    preview(ci_plot(sim, i) + labs(subtitle = paste0(i, " draws | Coverage ", pct(mean(t$Contains), 0),
                                                      " | Avg. width ", fmt(mean(t$Width)), " years")))
  }, "confidence_interval_construction", .95)
  gif(1:3, function(i) preview(null_plot(bundle$tests[["3.1"]], i)),
      "welch_rejection_regions", 1.1)
  invisible(TRUE)
}

