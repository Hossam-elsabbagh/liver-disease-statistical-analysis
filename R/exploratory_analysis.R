# Each record pairs a computed table and chart with its method and interpretation.
finding <- function(id, title, method, table, plot, result, rationale, limitation = NULL) {
  list(id = id, title = title, method = method, table = table, plot = plot,
       result = result, rationale = rationale, limitation = limitation)
}
group_finding <- function(data, id, value, title, group = "disease", log_axis = FALSE, limitation = NULL) {
  table <- group_describe(data, value, group)
  text <- paste(paste0(table$Group, " mean ", fmt(table$mean), ", median ", fmt(table$median),
                       ", SD ", fmt(table$sd), " (n=", table$n, ")"), collapse = ". ")
  finding(id, title, "Compute arithmetic means, medians and standard deviations with available observations.",
          table, group_box(data, value, group, log_axis, title), paste0(text, "."),
          "The box shows the median and central half. A diamond identifies the arithmetic mean.",
          limitation)
}
correlation_row <- function(data, x, y, group = "All records") {
  keep <- complete.cases(data[c(x, y)])
  a <- data[[x]][keep]
  b <- data[[y]][keep]
  rho <- if (length(a) > 2 && sd(a) > 0 && sd(b) > 0) cor(a, b, method = "spearman") else NA_real_
  data.frame(Group = group, X = variable_label(x, FALSE), Y = variable_label(y, FALSE),
             Paired_n = length(a), Spearman_rho = rho)
}
rho_text <- function(x) paste0("Spearman rho = ", fmt(x$Spearman_rho, 3), " (n=", x$Paired_n, ")")
gender_text <- function(x) {
  paste(paste0(x$Group, ": ", x$Cases, "/", x$n, " (", pct(x$Proportion), ")"), collapse = ". ")
}

explore <- function(data) {
  e <- list(
    group_finding(data, "1.1", "total_bilirubin", "Mean total bilirubin by disease status", log_axis = TRUE),
    group_finding(data, "1.2", "age", "Mean age by disease status"),
    group_finding(data, "1.3", "alt", "Mean ALT by disease status", log_axis = TRUE),
    group_finding(data, "1.4", "albumin", "Mean albumin by disease status"))
  rate <- disease_distribution(data)
  e[[5]] <- finding("1.5", "Liver disease share in the sample", "Divide each diagnosis count by the number of records with a diagnosis.",
                    rate, rate_chart(rate, "Recorded disease status", "Denominator: all displayed records", "disease"),
                    paste0(paste(paste0(rate$Group, ": ", rate$n, "/", sum(rate$n), " (", pct(rate$Proportion), ")"), collapse = ". "), "."),
                    "Bars display class proportions on the same baseline.")
  albumin <- as.data.frame(t(describe(data$albumin)))
  e[[6]] <- finding("1.6", "Distribution of albumin", "Summarize location, spread, quartiles and IQR flags.",
                    albumin, hist_chart(data, "albumin", 24, "Albumin among all records"),
                    sprintf("Mean %s, median %s, SD %s, central half %s to %s (n=%d).",
                            fmt(albumin$mean), fmt(albumin$median), fmt(albumin$sd), fmt(albumin$q1), fmt(albumin$q3), albumin$n),
                    "A histogram shows the frequency and shape. The reference line marks the mean.")
  e[[7]] <- group_finding(data, "1.7", "ag_ratio", "Albumin-to-globulin ratio by disease status")
  gender <- disease_rates(data, "gender")
  e[[8]] <- finding("1.8", "Gender and recorded liver disease", "Divide by the number of records within each gender.",
                    gender, rate_chart(gender, "Liver disease within each gender", group = "gender"),
                    paste0(gender_text(gender), "."), "Within-group bars account for unequal gender counts.")
  enzymes <- correlation_row(data, "alt", "ast")
  e[[9]] <- finding("1.9", "Association between ALT and AST", "Spearman rank correlation is less sensitive to extreme magnitudes than Pearson correlation.",
                    enzymes, scatter_chart(data, "alt", "ast", log_x = TRUE, log_y = TRUE),
                    paste0("The association is positive. ", rho_text(enzymes), "."),
                    "A log-scaled scatter plot makes the crowded low-value region visible while retaining extreme measurements.")
  trends <- do.call(rbind, lapply(split(data, data$disease, drop = TRUE), function(d)
    correlation_row(d, "age", "albumin", as.character(d$disease[1]))))
  e[[10]] <- finding("1.10", "Age and albumin by disease status", "Show straight-line descriptive trends and report rank correlation by disease status.",
                     trends, scatter_chart(data, "age", "albumin", "disease", trend = TRUE,
                                           title = "Age and albumin by disease status"),
                     paste0(paste(paste0(trends$Group, ": ", rho_text(trends)), collapse = ". "), "."),
                     "Separate colors and fitted lines reveal the direction and degree of overlap.")
  setNames(e, vapply(e, function(x) x$id, ""))
}

