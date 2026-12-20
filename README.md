# Liver Disease in Routine Blood Tests

[Submission guide and required files](DSAI307_Submission.md) · [Three-file submission ZIP](DSAI307_Submission.zip)

**DSAI 307 Statistical Inference · Zewail City · Fall 2026**

An end-to-end R study of the Indian Liver Patient Dataset (ILPD). The project explores routine blood-test measurements, compares mean bilirubin and albumin with Welch tests, and uses a Shiny dashboard to demonstrate how confidence intervals behave under repeated sampling.

[Quick start](#quick-start) · [Dashboard guide](#dashboard-guide) · [Dataset and methods](#dataset-and-methods) · [Key findings](#key-findings) · [Deliverables](#deliverables)

![Shiny dashboard overview showing 583 records, 11 variables, and a 71.4% recorded liver disease share](docs/dashboard-overview.png)

## Project at a glance

| Area | Scope |
| --- | --- |
| Dataset | 583 records, 10 features, and one recorded disease label |
| Coursework | 25 numbered tasks across exploration, research questions, hypothesis tests, and simulation |
| Dashboard | Nine pages, eight graph types, and interactive statistical labs |
| Outputs | Executed R notebook, 24-page report, 30-slide presentation, 32 figures, 32 statistical tables, and two GIFs |

## Quick start

Run the commands from the repository root after cloning.

```sh
git clone https://github.com/Hossam-elsabbagh/liver-disease-statistical-analysis.git
cd liver-disease-statistical-analysis
```

Install the project packages in an R console. The original build used **R 4.5.2**.

The standalone R Markdown notebook includes the course data and analysis functions. To knit it separately, use Pandoc and the R packages `rmarkdown`, `knitr`, `readr`, `dplyr`, `tidyr`, `ggplot2` and `withr`. The full build checks that the embedded data and functions match the project sources before generating outputs. It refreshes the three-file submission ZIP only after a successful report compilation and validation.

```r
install.packages(c(
  "knitr", "rmarkdown", "readr", "dplyr", "tidyr", "ggplot2",
  "shiny", "bslib", "plotly", "DT", "officer", "flextable",
  "zip", "ragg", "rvg", "withr"
))
```

### Run the Shiny dashboard

```r
shiny::runApp("app", launch.browser = TRUE)
```

The console prints the local address. The repository already contains the data and downloadable deliverables.

### Rebuild and validate the project

Install Pandoc for HTML rendering. A TeX distribution with `pdflatex` and `bibtex` on `PATH` enables local PDF compilation. The build still creates the Overleaf package when either TeX command is unavailable. Install the optional `gifski` package in R to regenerate the GIFs. [Pandoc installation](https://pandoc.org/installing.html) · [TinyTeX](https://yihui.org/tinytex/)

```sh
Rscript run_all.R
Rscript validation/validate_dashboard.R
```

The master script loads and audits the CSV, computes the analyses, exports tables and figures, prepares the LaTeX project, renders the notebook and PowerPoint, and checks the resulting files. The second command exercises dashboard behavior, including invalid inputs, graph generation, official and custom tests, simulation presets, and playback.

## Dashboard guide

The dashboard supports light and dark themes, responsive layouts, keyboard navigation, and reduced-motion preferences.

| Page | What you can do |
| --- | --- |
| Overview | See the study summary, dataset size, disease counts, and project team |
| Dataset explorer | Search and sort the cleaned records, inspect the dictionary and missingness, and download the CSV |
| Exploratory analysis | Browse the ten numbered tasks, filter by disease status, and export plots |
| Research questions | Read each question, method, result, and interpretation |
| Graph generator | Select a chart, change variables and filters, and export the graph or summary |
| Hypothesis tests | Inspect the two official Welch tests or run a custom comparison with your choice of significance level and alternative |
| Confidence intervals | Replay an Age experiment or set your own variable, sample size, repetitions, confidence level, and seed |
| Results and conclusions | Review the main findings, observed interval coverage, and study limits |
| Deliverables | Download the notebook, report, presentation, Overleaf package, cleaned data, and results |

The graph generator supports histograms, box plots, violin plots, bar charts, scatter plots, density plots, correlation heatmaps, and mean comparisons. Supported graphs can reveal shuffled records progressively. The interval lab offers play, pause, step, reset, and preset comparison controls. A fixed seed reproduces the draws, and playback speed changes only how quickly they appear.

## Dataset and methods

The supplied ILPD file contains **416 records with liver disease** (71.4%) and **167 without** (28.6%). The original field `Dataset` uses `1` for liver disease and `2` for no liver disease. The cleaned file replaces those codes with readable labels. [Original data](data/indian_liver_patient.csv) · [Cleaned data](data/cleaned_data.csv) · [Course brief](data/DSAI307_Project_Description.docx)

| Cleaned field | Measurement |
| --- | --- |
| `age` | Age in years, top-coded at 90 |
| `gender` | Recorded category, Female or Male |
| `total_bilirubin`, `direct_bilirubin` | Total and direct serum bilirubin |
| `alp`, `alt`, `ast` | Alkaline phosphatase, alanine aminotransferase, and aspartate aminotransferase activities |
| `total_protein`, `albumin` | Total serum protein and albumin concentration |
| `ag_ratio` | Reported albumin-to-globulin ratio |
| `disease` | Recorded liver disease label |

The code retains all 583 rows. Four missing albumin-to-globulin ratios remain missing, and summaries use available observations. Thirteen exact repeats beyond the first occurrence remain in the analysis because the file lacks independent patient identifiers. Three records with direct bilirubin above total bilirubin are flagged and included in a sensitivity check. The report uses conventional display units for laboratory variables because the UCI documentation gives no assay units or reference intervals. [Data dictionary](outputs/tables/data_dictionary.csv) · [Audit](outputs/tables/data_audit.csv) · [Missingness](outputs/tables/missing_values.csv)

### Analysis coverage

| Course section | Tasks | Methods and topics |
| --- | ---: | --- |
| Exploratory analysis | 10 | Grouped summaries and distributions for bilirubin, age, ALT, albumin, and A/G ratio. Disease shares, gender composition, ALT–AST correlation, and age–albumin patterns. |
| Assigned questions | 5 | Bilirubin bands, direct bilirubin and alkaline phosphatase, crude gender differences, age and serum proteins, and descriptive laboratory profiles. |
| Additional questions | 5 | Age and ALT, albumin and total protein, AST by gender, alkaline phosphatase by disease status, and disease shares by age and gender. |
| Hypothesis testing | 2 | Two-sided Welch independent-samples tests at α = 0.05. Sensitivity checks exclude exact repeats and use Wilcoxon rank-sum tests. |
| Confidence interval simulation | 3 | Fixed-seed draws with replacement from valid ages, Student’s t intervals, observed coverage, and interval widths. |

[Task-by-task findings](outputs/results/findings.csv) · [Requirements mapped to analyses and deliverables](requirements_checklist.md)

## Key findings

- Within the supplied records, the recorded disease share was **58.6%** in the lowest total-bilirubin band and **94.4%** in the highest.
- ALT and AST had a positive Spearman rank correlation of **ρ = 0.774** across 583 records.
- The crude disease share was **73.5%** among male records (324/441) and **64.8%** among female records (92/142), a gap of 8.7 percentage points.

### Welch comparisons

The contrast is the mean among records with liver disease minus the mean among records without liver disease. The two groups contained 416 and 167 records, respectively. Both tests rejected equal means at the 5% significance level.

| Measure | Disease mean | No-disease mean | Difference | 95% CI | t (df) | p-value |
| --- | ---: | ---: | ---: | --- | ---: | ---: |
| Total bilirubin (mg/dL) | 4.164 | 1.143 | +3.022 | [2.317, 3.727] | 8.422 (454.1) | 4.91 × 10⁻¹⁶ |
| Albumin (g/dL) | 3.061 | 3.344 | −0.284 | [−0.425, −0.142] | −3.948 (307.3) | 9.77 × 10⁻⁵ |

[Full Welch results](outputs/tables/welch_results.csv) · [Sensitivity analyses](outputs/tables/welch_sensitivity.csv)

### Age confidence intervals

The empirical mean age was **44.746 years**. Each experiment drew samples independently with replacement, built a Student’s t interval using the sample mean and standard error, and counted intervals that included the empirical mean. Together the three presets generated **70 nominal 95% intervals**.

| Experiment | Sample size | Repetitions | Observed coverage | Mean width | Seed |
| --- | ---: | ---: | ---: | ---: | ---: |
| 4.1 | 15 | 25 | 23/25 (92%) | 16.65 years | 30701 |
| 4.2 | 100 | 25 | 25/25 (100%) | 6.50 years | 30702 |
| 4.3 | 10 | 20 | 18/20 (90%) | 21.55 years | 30703 |

Larger samples produced narrower mean intervals in these runs. Coverage is the observed proportion across a limited number of repetitions. [Coverage table](outputs/tables/coverage.csv) · [Interval construction GIF](outputs/animations/confidence_interval_construction.gif) · [Welch rejection regions GIF](outputs/animations/welch_rejection_regions.gif)

### Interpretation limits

The ILPD records form a regional observational sample. The comparisons are unadjusted, and outcome labels, selection patterns, and missing patient identifiers limit interpretation. The descriptive laboratory profiles use thresholds derived from the supplied sample. The project’s scope is statistical inference coursework.

## Deliverables

| Deliverable | Files |
| --- | --- |
| Notebook | [Executed HTML](notebook/Liver_Disease_Analysis.html) · [R Markdown source](notebook/Liver_Disease_Analysis.Rmd) |
| Report | [PDF](report/Liver_Disease_Report.pdf) · [LaTeX source](report/main.tex) · [Overleaf ZIP](report/Overleaf_Project.zip) |
| Presentation | [Editable PowerPoint](presentation/Liver_Disease_Presentation.pptx) · [Speaker notes](presentation/Speaker_Notes.md) · [Discussion questions](presentation/Discussion_Questions.md) |
| Statistical outputs | [Results ZIP](outputs/results/Statistical_Results.zip) · [Summary](outputs/results/summary.txt) · [Tables](outputs/tables) · [PDF and 320 DPI PNG figures](outputs/figures) · [GIFs](outputs/animations) |
| Verification | [Automated validation](validation/validation_report.md) · [Dashboard and document review](validation/review.md) |

Download the executed HTML and open it in a browser to read the full notebook. To rebuild the report in Overleaf, upload the ZIP as a new project and compile `main.tex` with pdfLaTeX. The ZIP contains the bibliography, figures, and tables.

## Repository layout

```text
app/            Shiny app, graph generator, styles, and web assets
data/           Original data, cleaned data, and course brief
docs/           Dashboard preview
notebook/       R Markdown source and executed HTML
outputs/        Figures, tables, results, and animations
presentation/   PowerPoint, creation script, and presentation notes
R/              Shared preprocessing, analyses, simulation, and exporters
report/         PDF, LaTeX project, bibliography, and Overleaf archive
validation/    Automated checks and review notes
run_all.R       Reproducible build entry point
```

## Team

| Student | ID |
| --- | --- |
| Hossam Elsabbagh | 202202228 |
| Mohamed Islam | 202201690 |
| Ammar Ahmed | 202300877 |
| Abdelrahman Elsayed | 202202049 |

## Dataset citation

Ramana, B., & Venkateswarlu, N. (2022). *ILPD (Indian Liver Patient Dataset)*. UCI Machine Learning Repository. The source dataset is distributed under CC BY 4.0. [Dataset and DOI](https://doi.org/10.24432/C5D02C) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
