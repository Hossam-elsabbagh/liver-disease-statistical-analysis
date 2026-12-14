library(ggplot2)
disease_colors <- c("Liver Disease" = "#087E81", "No Liver Disease" = "#5168AA")
gender_colors <- c("Female" = "#8251A1", "Male" = "#297099")
accent <- "#087E81"
ink <- "#142C42"
covered_colors <- c("Contains mean" = "#087E81", "Misses mean" = "#B44C36")

chart_theme <- function() {
  theme_minimal(base_size = 13) +
    theme(plot.background = element_rect(fill = "white", color = NA),
          text = element_text(color = ink), axis.text = element_text(color = "#405970"),
          plot.title = element_text(face = "bold", size = 17, margin = margin(b = 5)),
          plot.subtitle = element_text(color = "#405970", size = 11, margin = margin(b = 10)),
          panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
          legend.position = "bottom", legend.title = element_blank(),
          plot.margin = margin(12, 16, 10, 14))
}
group_scales <- function(group) {
  pal <- switch(group, disease = disease_colors, gender = gender_colors, NULL)
  if (is.null(pal)) return(list())
  list(scale_fill_manual(values = pal), scale_color_manual(values = pal))
}
group_box <- function(data, value, group = "disease", log_axis = FALSE, title = variable_label(value, FALSE)) {
  data <- data[complete.cases(data[c(value, group)]), , drop = FALSE]
  means <- group_describe(data, value, group)
  p <- ggplot(data, aes(x = .data[[group]], y = .data[[value]], fill = .data[[group]])) +
    geom_boxplot(width = .55, alpha = .67, outlier.alpha = .40) +
    geom_point(data = means, aes(x = Group, y = mean), inherit.aes = FALSE,
               shape = 23, size = 3.8, fill = "#FAD17B", color = ink) +
    group_scales(group) + guides(fill = "none") + chart_theme() +
    labs(title = title,
         subtitle = if (log_axis) "Log display of raw-scale quartiles; diamond = arithmetic mean"
                    else "Diamond = arithmetic mean; line = median",
         x = NULL, y = variable_label(value))
  if (log_axis) p <- p + coord_transform(y = "log10")
  p
}
hist_chart <- function(data, value, bins = 26, title = variable_label(value, FALSE)) {
  p <- ggplot(data, aes(x = .data[[value]])) +
    geom_histogram(bins = bins, fill = accent, color = "white", linewidth = .3, na.rm = TRUE) +
    chart_theme() + labs(title = title, x = variable_label(value), y = "Records")
  if (any(is.finite(data[[value]]))) p <- p +
    geom_vline(xintercept = mean(data[[value]], na.rm = TRUE), color = "#A5432D", linetype = "dashed")
  p
}
scatter_chart <- function(data, x, y, group = NULL, log_x = FALSE, log_y = FALSE, trend = FALSE,
                          title = paste(variable_label(x, FALSE), "and", variable_label(y, FALSE))) {
  data <- data[complete.cases(data[c(x, y, group)]), , drop = FALSE]
  if (log_x) data <- data[data[[x]] > 0, , drop = FALSE]
  if (log_y) data <- data[data[[y]] > 0, , drop = FALSE]
  p <- ggplot(data, aes(x = .data[[x]], y = .data[[y]]))
  if (is.null(group)) p <- p + geom_point(alpha = .38, color = accent, size = 1.65)
  else p <- p + geom_point(aes(color = .data[[group]]), alpha = .46, size = 1.65) + group_scales(group)
  if (trend && nrow(data) > 2 && length(unique(data[[x]])) > 1) {
    if (is.null(group)) p <- p + geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = ink)
    else p <- p + geom_smooth(aes(color = .data[[group]]), method = "lm", formula = y ~ x, se = FALSE)
  }
  if (log_x) p <- p + scale_x_log10()
  if (log_y) p <- p + scale_y_log10()
  p + chart_theme() + labs(title = title, x = paste0(variable_label(x), if (log_x) ", log axis"),
                            y = paste0(variable_label(y), if (log_y) ", log axis"))
}
rate_chart <- function(rates, title, subtitle = "Percent within each displayed group", group = NULL) {
  rates$Group <- factor(rates$Group, levels = unique(rates$Group))
  p <- ggplot(rates, aes(Group, Proportion))
  if (is.null(group)) p <- p + geom_col(width = .65, fill = accent)
  else p <- p + geom_col(aes(fill = Group), width = .65) + group_scales(group) + guides(fill = "none")
  p + geom_text(aes(label = paste0(pct(Proportion), "\nn=", n)), vjust = -.26, size = 3.2, lineheight = .91) +
    scale_y_continuous(limits = c(0, 1.12), breaks = seq(0, 1, .25), labels = pct) +
    chart_theme() + labs(title = title, subtitle = subtitle, x = NULL, y = "Share of records")
}
save_chart <- function(plot, path, width = 8.4, height = 4.65) {
  ggplot2::ggsave(path, plot, width = width, height = height, dpi = 320,
                  bg = "white", device = if (grepl("\\.png$", path)) ragg::agg_png else function(filename, ...) grDevices::pdf(filename, ..., useDingbats = FALSE))
}



