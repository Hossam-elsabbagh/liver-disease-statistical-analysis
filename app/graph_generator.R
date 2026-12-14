graph_types <- c("Histogram", "Box plot", "Violin plot", "Bar chart", "Scatter plot",
                 "Density plot", "Correlation heatmap", "Mean comparison")
categorical <- c("gender", "disease")
filter_records <- function(data, gender, disease, age) {
  data[!is.na(data$age) & data$age >= age[1] & data$age <= age[2] &
         (gender == "All" | data$gender %in% gender) &
         (disease == "All" | data$disease %in% disease), , drop = FALSE]
}
graph_selection <- function(data, type, x, y, group, bins, trend, indicator, limits = NULL) {
  x_num <- x %in% measurements
  y_num <- y %in% measurements
  if (type %in% c("Histogram", "Density plot", "Scatter plot") && !x_num)
    stop("Choose a numerical X variable for this graph.")
  if (type == "Scatter plot" && (!y_num || x == y))
    stop("Choose a different numerical Y variable for the scatter plot.")
  if (type %in% c("Box plot", "Violin plot", "Mean comparison") && (x_num || !y_num))
    stop("Choose a categorical X variable and a numerical Y variable.")
  if (type == "Bar chart" && x_num) stop("Choose a categorical X variable for a count bar chart.")
  if (type == "Correlation heatmap") {
    if (nrow(data) < 3) stop("The heatmap needs at least three filtered records.")
    pairs <- expand.grid(X = measurements, Y = measurements, stringsAsFactors = FALSE)
    pairs$n <- pairs$Correlation <- NA_real_
    for (i in seq_len(nrow(pairs))) {
      row <- correlation_row(data, pairs$X[i], pairs$Y[i])
      pairs$n[i] <- row$Paired_n
      pairs$Correlation[i] <- row$Spearman_rho
    }
    short <- c("Age", "Total bili.", "Direct bili.", "ALP", "ALT", "AST", "Protein", "Albumin", "A/G ratio")
    pairs$X <- factor(pairs$X, levels = measurements, labels = short)
    pairs$Y <- factor(pairs$Y, levels = rev(measurements), labels = rev(short))
    plot <- ggplot(pairs, aes(X, Y, fill = Correlation)) +
      geom_tile(color = "white", linewidth = .7) +
      scale_fill_gradient2(low = "#546BB6", mid = "#EAF1F6", high = "#087E81", limits = c(-1, 1),
                           na.value = "#D9DFE5") +
      chart_theme() + theme(axis.text.x = element_text(angle = 35, hjust = 1)) +
      labs(title = "Spearman correlation matrix", x = NULL, y = NULL)
    return(list(chart = plot, table = pairs, n = nrow(data)))
  }
  needs_y <- type %in% c("Scatter plot", "Box plot", "Violin plot", "Mean comparison")
  key <- unique(c(x, if (needs_y) y, if (nzchar(group)) group))
  data <- data[complete.cases(data[key]), , drop = FALSE]
  if (!nrow(data)) stop("The selected filters leave no complete observations for this graph.")
  plot <- ggplot(data, aes(x = .data[[x]]))
  controls_group <- nzchar(group) && group != x
  color_group <- if (controls_group) group else if (!x_num) x else ""
  summary_group <- if (nzchar(color_group)) color_group else "All"
  if (type %in% c("Histogram", "Density plot")) {
    if (type == "Histogram") {
      if (controls_group) plot <- plot + geom_histogram(aes(fill = .data[[group]]), bins = bins, alpha = .63,
                                                        position = "identity", color = "white", linewidth = .2)
      else plot <- plot + geom_histogram(bins = bins, fill = accent, color = "white", linewidth = .3)
    } else {
      if (length(unique(data[[x]])) < 2) stop("Density needs at least two distinct X values.")
      if (controls_group) {
        adequate <- tapply(data[[x]], data[[group]], function(a) length(unique(a)) >= 2)
        if (any(!adequate[!is.na(adequate)])) stop("A displayed density group needs at least two distinct X values.")
        plot <- plot + geom_density(aes(fill = .data[[group]], color = .data[[group]]), alpha = .22)
      } else plot <- plot + geom_density(fill = "#BCE3E3", color = accent, alpha = .65)
    }
    if (indicator != "None") {
      fun <- if (indicator == "Mean") mean else median
      if (controls_group) {
        marks <- aggregate(data[[x]], list(Group = data[[group]]), fun)
        plot <- plot + geom_vline(data = marks, aes(xintercept = x, color = Group), linetype = 2)
      } else plot <- plot + geom_vline(xintercept = fun(data[[x]]), color = "#9B3E2C", linetype = 2)
    }
    plot <- plot + labs(y = if (type == "Histogram") "Records" else "Density")
  } else if (type == "Bar chart") {
    plot <- plot + geom_bar(aes(fill = .data[[color_group]]), position = "dodge", width = .67) +
      labs(y = "Records")
  } else if (type == "Scatter plot") {
    plot <- scatter_chart(data, x, y, if (controls_group) group else NULL, trend = trend)
    if (indicator != "None") {
      fun <- if (indicator == "Mean") mean else median
      plot <- plot + geom_hline(yintercept = fun(data[[y]]), linetype = 2, color = "#9B3E2C")
    }
  } else if (type == "Mean comparison") {
    means <- aggregate(data[[y]], data[unique(c(x, color_group))], mean)
    names(means)[ncol(means)] <- "Value"
    plot <- ggplot(means, aes(.data[[x]], Value, fill = .data[[color_group]])) +
      geom_col(position = "dodge", width = .66) + labs(y = paste("Mean", variable_label(y)))
    if (indicator == "Median") {
      med <- aggregate(data[[y]], data[unique(c(x, color_group))], median)
      names(med)[ncol(med)] <- "Value"
      plot <- plot + geom_point(data = med, aes(group = .data[[color_group]]),
                               position = position_dodge(.66), shape = 23, size = 3, fill = "#FAD17B")
    }
  } else {
    plot <- plot + aes(y = .data[[y]], fill = .data[[color_group]])
    if (type == "Box plot") plot <- plot + geom_boxplot(width = .57, alpha = .7)
    else {
      groups <- interaction(data[unique(c(x, color_group))], drop = TRUE)
      if (any(table(groups) < 2)) stop("Each displayed violin group needs at least two values.")
      plot <- plot + geom_violin(trim = FALSE, alpha = .57)
    }
    if (indicator != "None") plot <- plot + stat_summary(
      fun = if (indicator == "Mean") mean else median, geom = "point",
      position = position_dodge(.75), shape = 23, size = 3, fill = "#FAD17B")
    plot <- plot + labs(y = variable_label(y))
  }
  if (type != "Scatter plot") plot <- plot + group_scales(color_group) + chart_theme()
  if (nzchar(color_group) && color_group == x) plot <- plot + guides(fill = "none")
  if (!is.null(limits) && type == "Scatter plot") plot <- plot + coord_cartesian(xlim = limits$x, ylim = limits$y)
  if (!is.null(limits) && type == "Histogram") plot <- plot + scale_x_continuous(limits = limits$x)
  plot <- plot + labs(title = type, x = variable_label(x),
                      subtitle = if (is.null(limits)) NULL else "Progressive reveal of shuffled records (demonstration)")
  value <- if (needs_y) y else x
  if (type == "Bar chart") {
    table <- as.data.frame(stats::xtabs(reformulate(unique(c(x, color_group))), data))
    names(table)[ncol(table)] <- "n"
  } else if (type == "Scatter plot") {
    table <- if (controls_group) do.call(rbind, lapply(split(data, data[[group]], drop = TRUE),
      function(d) correlation_row(d, x, y, as.character(d[[group]][1])))) else correlation_row(data, x, y)
  } else if (summary_group == "All") table <- as.data.frame(t(describe(data[[value]])))
  else if (controls_group && !x_num) {
    data$combined <- interaction(data[[x]], data[[group]], sep = " / ", drop = TRUE)
    table <- group_describe(data, value, "combined")
  } else table <- group_describe(data, value, summary_group)
  list(chart = plot, table = table, n = nrow(data))
}

