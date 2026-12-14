# Compare the first group with the second using the Welch approximation.
welch_test <- function(data, value, group = "disease", alpha = .05, alternative = "two.sided") {
  stopifnot(value %in% measurements, group %in% c("gender", "disease"),
            is.finite(alpha), alpha > 0, alpha < 1,
            alternative %in% c("two.sided", "greater", "less"))
  split_data <- split(data[[value]], data[[group]], drop = TRUE)
  vectors <- lapply(split_data, function(x) x[is.finite(x)])
  if (length(vectors) != 2 || any(lengths(vectors) < 2)) stop("Two groups with at least two valid values each are required.")
  test <- t.test(vectors[[1]], vectors[[2]], alternative = alternative, var.equal = FALSE,
                 conf.level = 1 - alpha)
  summary <- group_describe(data, value, group)
  crit <- switch(alternative, two.sided = qt(c(alpha / 2, 1 - alpha / 2), test$parameter),
                 less = c(qt(alpha, test$parameter), Inf), greater = c(-Inf, qt(1 - alpha, test$parameter)))
  contrast <- paste(summary$Group, collapse = " minus ")
  null_sign <- switch(alternative, two.sided = "=", greater = "<=", less = ">=")
  alt_sign <- switch(alternative, two.sided = "!=", greater = ">", less = "<")
  tab <- data.frame(Measure = variable_label(value, FALSE), Contrast = contrast,
                    Group_A = summary$Group[1], Group_B = summary$Group[2],
                    n_A = summary$n[1], n_B = summary$n[2], Mean_A = summary$mean[1], Mean_B = summary$mean[2],
                    SD_A = summary$sd[1], SD_B = summary$sd[2], Difference = diff(rev(summary$mean)),
                    t = unname(test$statistic), df = unname(test$parameter), P_value = test$p.value,
                    CI_lower = test$conf.int[1], CI_upper = test$conf.int[2], Alpha = alpha,
                    Critical_left = unname(crit[1]), Critical_right = unname(crit[2]),
                    Decision = if (test$p.value < alpha) "Reject H0" else "Fail to reject H0")
  result <- sprintf("%s. %s = %s, %s CI [%s, %s]. Welch t(%s) = %s, p = %s.",
                    tab$Decision, tab$Contrast, fmt(tab$Difference, 3), pct(1 - alpha, 0),
                    fmt(tab$CI_lower, 3), fmt(tab$CI_upper, 3), fmt(tab$df, 1), fmt(tab$t, 3), p_display(tab$P_value))
  list(table = tab, groups = summary, alternative = alternative, critical = crit,
       H0 = paste("H0: mean difference", null_sign, "0"),
       H1 = paste("H1: mean difference", alt_sign, "0"),
       result = result)
}

null_plot <- function(test, stage = 3L) {
  tab <- test$table
  pos <- seq(min(-4, tab$t - .7, test$critical[is.finite(test$critical)] - .4),
             max(4, tab$t + .7, test$critical[is.finite(test$critical)] + .4), length.out = 1500)
  curve <- data.frame(t = pos, Density = dt(pos, tab$df))
  threshold <- test$critical
  left <- curve[curve$t <= threshold[1], ]
  right <- curve[curve$t >= threshold[2], ]
  p_left <- switch(test$alternative, "two.sided" = -abs(tab$t), "less" = tab$t, "greater" = -Inf)
  p_right <- switch(test$alternative, "two.sided" = abs(tab$t), "less" = Inf, "greater" = tab$t)
  p <- ggplot(curve, aes(t, Density))
  if (stage >= 2) {
    p <- p + geom_area(data = left, fill = "#DB8570", alpha = .6) +
      geom_area(data = right, fill = "#DB8570", alpha = .6) +
      geom_vline(xintercept = threshold[is.finite(threshold)], color = "#9B3E2C", linetype = 2)
  }
  if (stage >= 3) {
    p <- p + geom_area(data = subset(curve, t <= p_left), fill = "#397FBC", alpha = .65) +
      geom_area(data = subset(curve, t >= p_right), fill = "#397FBC", alpha = .65) +
      geom_vline(xintercept = tab$t, color = "#195286", linewidth = .9)
  }
  p + geom_line(color = ink, linewidth = .8) + chart_theme() +
    labs(title = paste(tab$Measure, "- Welch reference distribution"),
         subtitle = switch(as.character(stage), "1" = "1. Reference t curve under H0",
                           "2" = "2. Dashed boundaries and coral rejection regions",
                           paste0("Coral: rejection regions  |  Blue: p-value tails and observed t = ", fmt(tab$t))),
         x = paste0("t statistic (df = ", fmt(tab$df, 1), ")"), y = "Density")
}

official_tests <- function(data) {
  results <- list()
  for (v in c("total_bilirubin", "albumin")) {
    result <- welch_test(data, v)
    clean_pairs <- data[!duplicated(data), , drop = FALSE]
    dedup <- welch_test(clean_pairs, v)
    groups <- split(data[[v]], data$disease)
    rank <- wilcox.test(groups[[1]], groups[[2]], exact = FALSE)
    result$sensitivity <- data.frame(
      Analysis = c("Welch full sample", "Welch excluding exact repeats", "Wilcoxon rank-sum"),
      Effect = c(result$table$Difference, dedup$table$Difference, NA_real_),
      P_value = c(result$table$P_value, dedup$table$P_value, rank$p.value))
    result$plot <- null_plot(result)
    result$distribution <- group_box(data, v, log_axis = v == "total_bilirubin")
    result$interpretation <- if (result$table$P_value < result$table$Alpha)
      paste("The observed data support a difference in mean", tolower(result$table$Measure),
            "under the independent-group assumptions.") else
      paste("The observed data provide insufficient evidence of a mean difference in", tolower(result$table$Measure), ".")
    results[[v]] <- result
  }
  setNames(results, c("3.1", "3.2"))
}

