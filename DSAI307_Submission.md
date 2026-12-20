# Liver Disease in Routine Blood Tests

**DSAI 307 · Statistical Inference · Zewail City · Fall 2026**

[**Open the GitHub repository**](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis) · [Download the full project](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/archive/refs/heads/main.zip) · [View the task checklist](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/requirements_checklist.md)

## Submission files

[Download the three required files together (ZIP)](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/raw/refs/heads/main/DSAI307_Submission.zip)

| Deliverable | Contents |
| --- | --- |
| [R Markdown notebook](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/notebook/Liver_Disease_Analysis.Rmd) | Data preparation, commented R code, statistical methods, figures and interpretations for 25 tasks |
| [PDF report](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/report/Liver_Disease_Report.pdf) | 24 pages covering the research questions, assumptions, findings, limitations and supplementary figures |
| [PowerPoint presentation](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/presentation/Liver_Disease_Presentation.pptx) | 30 slides with speaker notes, including five appendix slides for discussion |

For a quick review, [download the HTML notebook](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/raw/refs/heads/main/notebook/Liver_Disease_Analysis.html) and open it in a browser. The PDF and slides can be downloaded from their GitHub file pages.

## Project team

| Student | University ID |
| --- | --- |
| Hossam Elsabbagh | 202202228 |
| Mohamed Islam | 202201690 |
| Ammar Ahmed | 202300877 |
| Abdelrahman Elsayed | 202202049 |

## Research question and data

How do routine blood measurements differ between records with and without a liver disease label, and how precisely can we estimate those differences?

We analyzed the [course CSV](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/data/indian_liver_patient.csv) from the [UCI Indian Liver Patient Dataset](https://doi.org/10.24432/C5D02C). Of 583 records, 416 carried a liver disease label (71.4%) and 167 did not. This percentage describes the study sample. Patient selection limits generalization to the wider population.

We retained all records. Four missing albumin-to-globulin ratios reduced that analysis to 579 observations. We checked the influence of 13 exact repeats on both mean comparisons and of three inconsistent bilirubin measurements on the direct bilirubin analysis.

## Assessment guide

| Part | Weight | Evidence | Slides |
| --- | ---: | --- | --- |
| 1. Exploratory analysis | 10% | Tasks 1.1–1.10 compare group means, distributions, disease proportions, enzyme correlations and age trends. | 6–12, 26 |
| 2. Research questions | 10% | Tasks 2.1.1–2.1.5 answer the assigned questions. Tasks 2.2.1–2.2.5 examine age and ALT, albumin and total protein, AST by gender, ALP by disease status, and age–gender strata. | 7, 9, 11–14, 27–28 |
| 3. Hypothesis testing | 10% | Tasks 3.1–3.2 state both hypotheses, justify Welch’s test and report estimates, intervals, p-values and decisions. | 15–17 |
| 4. Simulation | 10% | Tasks 4.1–4.3 give sample means, 95% intervals, coverage and width comparisons for 70 samples. | 18–21, 29–30 |
| 5. Documentation | 10% | The notebook explains the implementation. The report presents the study design, captioned results, assumptions and limitations. | 2–5, 22–24 |
| 6. Presentation and discussion | 50% | The main presentation covers the findings and an interval demonstration. The appendix provides additional charts for discussion. | 1–30 |

## Main findings

The recorded disease share rose from 58.6% in the lowest total bilirubin band to 94.4% in the highest. ALT and AST showed a strong positive rank correlation (Spearman’s ρ = 0.774). Direct bilirubin and alkaline phosphatase showed a weaker association (ρ = 0.368).

Of 121 records with above-median bilirubin and ALT and albumin at or below its median, 110 carried the disease label (90.9%). Those 110 records represent only 26.4% of all 416 disease records. The profile describes a subgroup and has limited reach across the full disease group.

### Differences in group means

We subtracted the mean without disease from the mean with disease. For each marker, the null hypothesis was a zero mean difference and the alternative was a nonzero difference. Two-sided Welch tests allowed unequal variances at α = 0.05 per test.

| Marker | With disease | Without disease | Difference | 95% CI | p-value |
| --- | ---: | ---: | ---: | --- | ---: |
| Total bilirubin | 4.164 | 1.143 | +3.022 | 2.317 to 3.727 | 4.91 × 10⁻¹⁶ |
| Albumin | 3.061 | 3.344 | −0.284 | −0.425 to −0.142 | 9.77 × 10⁻⁵ |

Both intervals exclude zero, so we rejected both null hypotheses. Excluding exact repeats preserved both decisions. We selected albumin after examining the data, so this result is exploratory. The distributions overlap, and individual diagnosis would require independent validation.

### Confidence interval simulation

We sampled ages with replacement and compared each Student’s t interval with the empirical mean of 44.746 years.

| Task | Sample size | Intervals containing the mean | Coverage | Mean width | Seed |
| --- | ---: | ---: | ---: | ---: | ---: |
| 4.1 | 15 | 23/25 | 92% | 16.65 years | 30701 |
| 4.2 | 100 | 25/25 | 100% | 6.50 years | 30702 |
| 4.3 | 10 | 18/20 | 90% | 21.55 years | 30703 |

Increasing the sample size from 15 to 100 reduced mean width by about 61%. Two more intervals covered the mean in this run. The observed 25/25 result reflects a finite experiment. Long-run coverage remains uncertain with so few repetitions.

## Reproducibility and supporting material

- [Setup instructions and dependencies](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis#quick-start) and [R build script](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/run_all.R)
- [Analysis functions](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/tree/main/R), [numeric results](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/tree/main/outputs/tables) and [figures](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/tree/main/outputs/figures)
- [Shiny dashboard source](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/tree/main/app) with interactive charts and a confidence interval simulator
- [Validation checks](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/tree/main/validation) and [LaTeX report source](https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis/blob/main/report/main.tex)
