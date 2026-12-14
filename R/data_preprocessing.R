project_title <- "Liver Disease in Routine Blood Tests"
dataset_url <- "https://doi.org/10.24432/C5D02C"
team <- data.frame(Student = c("Hossam Elsabbagh", "Mohamed Islam", "Ammar Ahmed", "Abdelrahman Elsayed"),
                   ID = c("202202228", "202201690", "202300877", "202202049"))
disease_levels <- c("Liver Disease", "No Liver Disease")
source_columns <- c("Age", "Gender", "Total_Bilirubin", "Direct_Bilirubin",
                    "Alkaline_Phosphotase", "Alamine_Aminotransferase",
                    "Aspartate_Aminotransferase", "Total_Protiens", "Albumin",
                    "Albumin_and_Globulin_Ratio", "Dataset")
field_names <- c("age", "gender", "total_bilirubin", "direct_bilirubin", "alp",
                 "alt", "ast", "total_protein", "albumin", "ag_ratio", "disease")
dictionary <- data.frame(
  Variable = field_names,
  Label = c("Age", "Gender", "Total bilirubin", "Direct bilirubin",
            "Alkaline phosphatase", "ALT", "AST", "Total protein",
            "Albumin", "Albumin-to-globulin ratio", "Disease status"),
  Description = c("Age at record, top-coded at 90", "Recorded Female or Male category",
                  "Total serum bilirubin", "Direct serum bilirubin", "Alkaline phosphatase activity",
                  "Alanine aminotransferase activity", "Aspartate aminotransferase activity",
                  "Total serum protein", "Serum albumin concentration", "Reported albumin/globulin ratio",
                  "Expert label: 1 = Liver Disease, 2 = No Liver Disease"),
  Units = c("years", "-", rep("mg/dL*", 2), rep("U/L*", 3),
            rep("g/dL*", 2), "unitless", "-"),
  Type = c("integer", "factor", rep("numeric", 8), "factor"),
  stringsAsFactors = FALSE
)
measurements <- field_names[dictionary$Type != "factor"]
variable_label <- function(x, units = TRUE) {
  index <- match(x, dictionary$Variable)
  label <- dictionary$Label[index]
  unit <- dictionary$Units[index]
  ifelse(is.na(index), x, ifelse(units & !unit %in% c("-", "unitless"),
                                paste0(label, " (", sub("\\*", "", unit), ")"), label))
}
fmt <- function(x, digits = 2) formatC(x, digits = digits, format = "f")
pct <- function(x, digits = 1) paste0(fmt(100 * x, digits), "%")
p_display <- function(x) format.pval(x, digits = 3, eps = 1e-16)
unit_note <- "* Conventional lab units are shown for readability. UCI does not supply assay units or lab reference ranges."
limitations <- c(
  "This regional observational sample does not estimate prevalence for India or for the general population.",
  "Selection and referral could influence the class imbalance. Sex, age, and clinical factors may confound crude associations.",
  "No patient identifiers or collection dates are provided. Exact duplicates may be separate patients and independence cannot be confirmed.",
  "Four missing ratios are handled with available observations. Skewed laboratory values and extreme records can influence means.",
  "The exploratory comparisons are unadjusted and numerous. The additional albumin claim was formulated using the available data.",
  "The simulation treats the supplied Age records as a finite empirical benchmark. Its sampling is with replacement.",
  "The reported laboratory patterns are suitable for statistical discussion only. They do not establish diagnostic thresholds."
)

# Accept the supplied CSV path; return typed data and a reproducible audit.
prepare_data <- function(path) {
  raw <- readr::read_csv(path, show_col_types = FALSE, na = c("", "NA", "?"),
                        col_types = readr::cols(.default = readr::col_double(),
                                               Age = readr::col_integer(), Gender = readr::col_character(),
                                               Dataset = readr::col_integer()))
  stopifnot(identical(names(raw), source_columns))
  readr::stop_for_problems(raw)
  data <- raw
  names(data) <- field_names
  invalid <- setNames(integer(length(field_names)), field_names)
  for (v in measurements) {
    bad <- !is.na(data[[v]]) & (!is.finite(data[[v]]) | data[[v]] < 0)
    if (v == "age") bad <- bad | (!is.na(data[[v]]) & data[[v]] > 90)
    invalid[v] <- sum(bad)
    data[[v]][bad] <- NA
  }
  invalid["gender"] <- sum(!is.na(data$gender) & !data$gender %in% c("Female", "Male"))
  invalid["disease"] <- sum(!is.na(data$disease) & !data$disease %in% 1:2)
  data$gender <- factor(data$gender, levels = c("Female", "Male"))
  data$disease <- factor(data$disease, levels = 1:2, labels = disease_levels)
  missing <- data.frame(Variable = dictionary$Label, Original = as.integer(colSums(is.na(raw))),
                        Invalid_recoded = unname(invalid), Cleaned = as.integer(colSums(is.na(data))))
  audit <- data.frame(
    Measure = c("Original rows", "Columns including target", "Original missing cells", "Rows with missing fields",
                "Exact repeats beyond first", "Rows in repeat sets", "Invalid cells recoded NA",
                "Direct bilirubin above total", "Albumin above total protein", "Rows excluded", "Final rows"),
    Value = c(nrow(raw), ncol(raw), sum(is.na(raw)), sum(!complete.cases(raw)), sum(duplicated(raw)),
              sum(duplicated(raw) | duplicated(raw, fromLast = TRUE)), sum(invalid),
              sum(data$direct_bilirubin > data$total_bilirubin, na.rm = TRUE),
              sum(data$albumin > data$total_protein, na.rm = TRUE), 0, nrow(data))
  )
  list(raw = raw, data = data, audit = audit, missing = missing)
}

# Summarize one numeric vector, reporting its effective sample size and shape.
describe <- function(x) {
  x <- x[is.finite(x)]
  n <- length(x)
  if (!n) return(setNames(c(0, rep(NA_real_, 9)),
                         c("n", "mean", "median", "sd", "min", "q1", "q3", "max", "IQR_flags", "skewness")))
  q <- quantile(x, c(.25, .75), names = FALSE)
  spread <- diff(q)
  s <- sd(x)
  c(n = n, mean = mean(x), median = median(x), sd = s, min = min(x),
    q1 = q[1], q3 = q[2], max = max(x),
    IQR_flags = sum(x < q[1] - 1.5 * spread | x > q[2] + 1.5 * spread),
    skewness = if (is.finite(s) && s > 0) mean((x - mean(x))^3) / mean((x - mean(x))^2)^1.5 else NA_real_)
}
describe_all <- function(data) {
  result <- as.data.frame(t(vapply(data[measurements], describe, numeric(10))))
  data.frame(Variable = variable_label(rownames(result)), result, row.names = NULL, check.names = FALSE)
}
group_describe <- function(data, value, group = "disease") {
  vectors <- split(data[[value]], data[[group]], drop = TRUE)
  if (!length(vectors)) return(data.frame(Group = character(), n = integer()))
  data.frame(Group = names(vectors),
             as.data.frame(t(vapply(vectors, describe, numeric(10)))), row.names = NULL)
}
disease_distribution <- function(data) {
  counts <- table(data$disease)
  data.frame(Group = names(counts), n = as.integer(counts),
             Proportion = as.numeric(counts) / sum(counts), Percent = as.numeric(counts) * 100 / sum(counts))
}
disease_rates <- function(data, group) {
  subsets <- split(data$disease, data[[group]], drop = TRUE)
  n <- vapply(subsets, function(x) sum(!is.na(x)), integer(1))
  cases <- vapply(subsets, function(x) sum(x == disease_levels[1], na.rm = TRUE), integer(1))
  data.frame(Group = names(n), n = unname(n), Cases = unname(cases),
             No_disease = unname(n - cases), Proportion = unname(cases / n))
}
audit_value <- function(audit, label) audit$Value[match(label, audit$Measure)]
