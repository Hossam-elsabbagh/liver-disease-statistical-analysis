official_design <- data.frame(
  ID = c("4.1", "4.2", "4.3"), Size = c(15L, 100L, 10L),
  Repetitions = c(25L, 25L, 20L), Seed = c(30701L, 30702L, 30703L)
)

# Sample independently with replacement; each column is one complete precomputed draw.
simulate_intervals <- function(population, size, repetitions, confidence = .95, seed = 30701L) {
  pool <- population[is.finite(population)]
  stopifnot(length(pool) >= 2, size >= 2, size == as.integer(size), repetitions >= 1,
            repetitions == as.integer(repetitions), confidence > 0, confidence < 1,
            is.finite(seed), seed >= 0, seed <= .Machine$integer.max, seed == as.integer(seed))
  draws <- withr::with_seed(seed,
    matrix(pool[sample.int(length(pool), size * repetitions, replace = TRUE)], nrow = size))
  estimate <- colMeans(draws)
  s <- apply(draws, 2, sd)
  error <- s / sqrt(size)
  critical <- qt((1 + confidence) / 2, df = size - 1)
  lower <- estimate - critical * error
  upper <- estimate + critical * error
  target <- mean(pool)
  table <- data.frame(Sample = seq_len(repetitions), Size = size, Mean = estimate,
                      SD = s, SE = error, Critical_t = critical, Lower = lower, Upper = upper,
                      Width = upper - lower, Contains = lower <= target & target <= upper)
  list(pool = pool, draws = draws, table = table, target = target, confidence = confidence, seed = seed)
}
official_simulations <- function(data) {
  setNames(lapply(seq_len(nrow(official_design)), function(i) {
    x <- official_design[i, ]
    simulate_intervals(data$age, x$Size, x$Repetitions, .95, x$Seed)
  }), official_design$ID)
}
summarize_simulations <- function(sims) {
  do.call(rbind, lapply(names(sims), function(id) {
    x <- sims[[id]]
    t <- x$table
    data.frame(Experiment = id, Size = t$Size[1], Repetitions = nrow(t), Covered = sum(t$Contains),
               Coverage = mean(t$Contains), Confidence = x$confidence, Mean_width = mean(t$Width),
               Mean_of_means = mean(t$Mean), SD_of_means = sd(t$Mean),
               Population_mean = x$target, Seed = x$seed)
  }))
}
ci_plot <- function(sim, index = nrow(sim$table), variable = "age") {
  t <- head(sim$table, index)
  t$Coverage <- ifelse(t$Contains, "Contains mean", "Misses mean")
  ggplot(t, aes(Mean, Sample, color = Coverage)) +
    geom_vline(xintercept = sim$target, color = ink, linetype = 2, linewidth = .64) +
    geom_segment(aes(x = Lower, xend = Upper, yend = Sample), linewidth = .9) +
    geom_point(size = 2) + scale_color_manual(values = covered_colors) +
    coord_cartesian(xlim = range(c(sim$table$Lower, sim$table$Upper, sim$target)),
                    ylim = c(.5, nrow(sim$table) + .5)) + chart_theme() +
    labs(title = paste0(pct(sim$confidence, 0), " confidence intervals for the mean"),
         subtitle = paste0("n = ", t$Size[1], " per draw; reference mean = ", fmt(sim$target, 3)),
         x = variable_label(variable), y = "Sample number")
}
simulation_comparisons <- function(sims, variable = "age") {
  summary <- summarize_simulations(sims)
  summary$Sample_size <- factor(summary$Size, levels = sort(unique(summary$Size)))
  summary$Coverage_label <- paste0(summary$Covered, "/", summary$Repetitions)
  coverage <- ggplot(summary, aes(Sample_size, Coverage)) + geom_col(fill = accent, width = .63) +
    geom_hline(yintercept = summary$Confidence[1], color = "#9B3E2C", linetype = 2) +
    geom_text(aes(label = Coverage_label), nudge_y = -.04, color = "white", size = 4) +
    scale_y_continuous(limits = c(0, 1.04), breaks = seq(0, 1, .25), labels = pct) + chart_theme() +
    labs(title = "Observed interval coverage", subtitle = "Dashed line shows the nominal confidence level",
         x = "Sample size", y = "Fraction containing the mean")
  width <- ggplot(summary, aes(Sample_size, Mean_width)) + geom_col(fill = accent, width = .63) +
    geom_text(aes(label = fmt(Mean_width)), vjust = -.4, color = ink, size = 4) +
    scale_y_continuous(expand = expansion(mult = c(0, .17))) + chart_theme() +
    labs(title = "Average interval width by sample size", x = "Sample size", y = variable_label(variable))
  means <- do.call(rbind, lapply(sims, function(s) s$table))
  means$Sample_size <- factor(means$Size, levels = sort(unique(means$Size)))
  means_plot <- ggplot(means, aes(Sample_size, Mean)) +
    geom_hline(yintercept = sims[[1]]$target, linetype = 2, color = "#9B3E2C") +
    geom_boxplot(outlier.shape = NA, width = .47, fill = "#C7E8E7") +
    geom_point(position = position_jitter(width = .12, height = 0, seed = 307), alpha = .65, color = accent) +
    chart_theme() + labs(title = "Distribution of sample means", x = "Sample size", y = variable_label(variable))
  list(coverage = coverage, interval_width = width, sample_means = means_plot)
}

