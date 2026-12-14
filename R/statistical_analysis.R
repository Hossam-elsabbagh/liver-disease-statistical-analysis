paired_finding <- function(data, id, title, x, y, limitation, log_x = FALSE, log_y = FALSE, trend = TRUE) {
  result <- correlation_row(data, x, y)
  finding(id, title, "Use Spearman rank correlation on complete pairs.",
          result, scatter_chart(data, x, y, log_x = log_x, log_y = log_y, trend = trend),
          paste0(rho_text(result), "."), "The scatter shows the spread of pairs and the direction of the relationship.", limitation)
}

research <- function(data) {
  q <- vector("list", 10)
  b <- data
  boundaries <- unique(as.numeric(quantile(b$total_bilirubin, c(.25, .5, .75), na.rm = TRUE)))
  intervals <- cut(b$total_bilirubin, c(-Inf, boundaries, Inf), include.lowest = TRUE)
  b$bilirubin_band <- factor(intervals, labels = c(
    paste0("<= ", boundaries[1]), paste0(head(boundaries, -1), " to ", tail(boundaries, -1)),
    paste0("> ", tail(boundaries, 1))))
  tab <- disease_rates(b, "bilirubin_band")
  q[[1]] <- finding("2.1.1", "Is higher total bilirubin associated with liver disease?",
                    "Split measured values at sample quartiles; boundary ties stay in the lower band. Compare within-band disease proportions.",
                    tab, rate_chart(tab, "Liver disease share by total bilirubin", "Sample quartile bands (mg/dL)"),
                    sprintf("Disease share was %s (n=%d) in the lowest band and %s (n=%d) in the highest band.",
                            pct(tab$Proportion[1]), tab$n[1], pct(tail(tab$Proportion, 1)), tail(tab$n, 1)),
                    "A shared percentage scale shows how the recorded label changes across ordered bands.",
                    "Bands describe these data. Bilirubin may also have informed the recorded disease label.")
  full <- correlation_row(data, "direct_bilirubin", "alp", "All available pairs")
  consistent <- dplyr::filter(data, direct_bilirubin <= total_bilirubin)
  check <- correlation_row(consistent, "direct_bilirubin", "alp", "Exclude direct above total")
  q[[2]] <- finding("2.1.2", "Do direct bilirubin and alkaline phosphatase rise together?",
                    "Use Spearman correlation. Repeat after excluding records with reported direct bilirubin above total.",
                    rbind(full, check), scatter_chart(data, "direct_bilirubin", "alp", log_x = TRUE, log_y = TRUE),
                    paste0("All pairs: ", rho_text(full), ". Consistency check: ", rho_text(check), "."),
                    "Log axes reveal the dense region and the high-end variation.",
                    "A positive rank relationship does not imply that every high direct bilirubin value co-occurs with high ALP.")
  gender <- disease_rates(data, "gender")
  male <- gender$Proportion[gender$Group == "Male"]
  female <- gender$Proportion[gender$Group == "Female"]
  q[[3]] <- finding("2.1.3", "Is recorded liver disease more frequent among male patients?",
                    "Compare within-gender proportions, absolute percentage-point difference and crude prevalence ratio.",
                    transform(gender, Male_minus_female_pp = c(NA, 100 * (male - female)),
                              Male_to_female_ratio = c(NA, male / female)),
                    rate_chart(gender, "Recorded disease by gender", group = "gender"),
                    sprintf("Male %s versus female %s, a difference of %s percentage points (ratio %s).",
                            pct(male), pct(female), fmt(100 * (male - female), 1), fmt(male / female)),
                    "The percentage denominator is each gender's sample size.",
                    "The figures are crude sample prevalence. Age, clinical factors and selection could influence the difference.")
  age <- rbind(correlation_row(data, "age", "albumin"), correlation_row(data, "age", "total_protein"))
  long <- tidyr::pivot_longer(data[c("age", "albumin", "total_protein")], -age,
                              names_to = "Measure", values_to = "Value")
  long$Measure <- variable_label(long$Measure, FALSE)
  plot <- ggplot(long, aes(age, Value)) + geom_point(color = accent, alpha = .28, size = 1.2) +
    geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = ink) +
    facet_wrap(~ Measure, scales = "free_y") + chart_theme() +
    labs(title = "Age, albumin and total protein", x = "Age (years)", y = "Concentration (g/dL)")
  q[[4]] <- finding("2.1.4", "Do albumin and total protein tend to be lower at older ages?",
                    "Estimate separate Spearman correlations using complete age-marker pairs.", age, plot,
                    paste0("Albumin: ", rho_text(age[1, ]), ". Total protein: ", rho_text(age[2, ]), "."),
                    "Small multiples show the directions and dispersion on separate concentration scales.",
                    "Age is top-coded at 90. Cross-sectional associations cannot describe within-person changes over time.")
  p <- data[complete.cases(data[c("total_bilirubin", "alt", "albumin", "age", "ast", "disease")]), ]
  cutoffs <- vapply(p[c("total_bilirubin", "alt", "albumin")], median, numeric(1))
  high_b <- p$total_bilirubin > cutoffs[1]
  high_a <- p$alt > cutoffs[2]
  lower_alb <- p$albumin <= cutoffs[3]
  # Four disjoint groups make denominators and overlap explicit.
  p$profile <- factor(ifelse(high_b & high_a & lower_alb, "High TB + ALT\nLower albumin",
                      ifelse(high_b & high_a, "High TB + ALT\nHigher albumin",
                      ifelse(high_b | high_a, "One high\nmarker", "Neither\nhigh"))),
                      levels = c("Neither\nhigh", "One high\nmarker", "High TB + ALT\nHigher albumin",
                                 "High TB + ALT\nLower albumin"))
  profiles <- disease_rates(p, "profile")
  profiles$Median_age <- as.numeric(tapply(p$age, p$profile, median))
  profiles$Median_AST <- as.numeric(tapply(p$ast, p$profile, median))
  q[[5]] <- finding("2.1.5", "Which multivariable laboratory profiles are common?",
                    sprintf("Define disjoint groups using sample medians: TB > %s, ALT > %s and albumin <= %s. Summarize age and AST within profiles.",
                            fmt(cutoffs[1]), fmt(cutoffs[2]), fmt(cutoffs[3])),
                    profiles, rate_chart(profiles, "Observed disease in four lab profiles", "TB = total bilirubin; counts below each percentage"),
                    sprintf("The joint high-TB/high-ALT and lower-albumin group held %d records with %s recorded disease. The neither-high group held %d with %s.",
                            tail(profiles$n, 1), pct(tail(profiles$Proportion, 1)), profiles$n[1], pct(profiles$Proportion[1])),
                    "A four-group comparison shows overlap of the marker patterns and displays each group size.",
                    "Median thresholds describe this dataset. Clinical cutoffs and prospective validation are outside this study.")
  q[[6]] <- paired_finding(data, "2.2.1", "Does ALT tend to vary with age?", "age", "alt",
                           "Age is top-coded and the comparison is unadjusted.", log_y = TRUE)
  q[[7]] <- paired_finding(data, "2.2.2", "How is albumin related to total protein?", "albumin", "total_protein",
                           "Albumin contributes to total protein, giving this association a part-whole component.")
  q[[8]] <- group_finding(data, "2.2.3", "ast", "Do AST levels differ by recorded gender?", "gender", TRUE,
                          "The means are tail-sensitive. Case mix, age and other clinical factors may differ by gender.")
  q[[9]] <- group_finding(data, "2.2.4", "alp", "Does alkaline phosphatase differ by disease status?", "disease", TRUE,
                          "Extreme measurements influence arithmetic means and group distributions overlap.")
  ages <- data
  ages$Age_band <- cut(ages$age, c(-Inf, 35, 55, Inf), right = FALSE, labels = c("Under 35", "35-54", "55 and older"))
  by_age <- do.call(rbind, lapply(split(ages, ages$Age_band), function(z) {
    out <- disease_rates(z, "gender")
    out$Age_band <- z$Age_band[1]
    out
  }))
  dodge <- position_dodge(width = .75)
  plot <- ggplot(by_age, aes(Age_band, Proportion, fill = Group)) +
    geom_col(position = dodge, width = .67) +
    geom_text(aes(label = paste0(pct(Proportion, 0), "\nn=", n)), position = dodge,
              vjust = -.25, size = 3.1, lineheight = .9) + group_scales("gender") +
    scale_y_continuous(limits = c(0, 1.1), breaks = seq(0, 1, .25), labels = pct) +
    chart_theme() + labs(title = "Recorded liver disease across age and gender", x = "Age band", y = "Within-group share")
  idx <- which.max(by_age$Proportion)
  q[[10]] <- finding("2.2.5", "How does the disease share vary across age and gender groups?",
                     "Cross-tabulate three round age bands with recorded gender and calculate within-cell proportions.",
                     by_age, plot,
                     sprintf("The highest share was %s among %s records aged %s (n=%d).",
                             pct(by_age$Proportion[idx]), tolower(by_age$Group[idx]),
                             by_age$Age_band[idx], by_age$n[idx]),
                     "Paired bars show where crude gender differences vary by age band.",
                     "Small cells and multiple comparisons may give unstable contrasts. This is a descriptive stratification.")
  setNames(q, vapply(q, function(x) x$id, ""))
}


