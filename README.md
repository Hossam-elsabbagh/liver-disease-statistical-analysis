# Liver Disease in Routine Blood Tests

DSAI 307 Statistical Inference, Zewail City, Fall 2026. An R project using the supplied Indian Liver Patient Dataset. It covers 10 exploratory analyses, 10 research questions, two Welch mean comparisons and three experiments with confidence intervals for Age.

| Student | ID |
|---|---|
| Hossam Elsabbagh | 202202228 |
| Mohamed Islam | 202201690 |
| Ammar Ahmed | 202300877 |
| Abdelrahman Elsayed | 202202049 |

## Run the project

Install R 4.5 or newer and [Pandoc](https://pandoc.org/installing.html). RStudio includes Pandoc. Install a standard LaTeX distribution such as [TinyTeX](https://yihui.org/tinytex/) for the PDF. Make `pdflatex` and `bibtex` available on `PATH`.

```r
install.packages(c("knitr", "rmarkdown", "readr", "dplyr", "tidyr", "ggplot2",
  "shiny", "bslib", "plotly", "DT", "officer", "flextable", "zip", "ragg",
  "rvg", "withr", "gifski"))
```

From this project directory, run:

```shell
Rscript run_all.R
```

Start the dashboard from an R console in the same directory:

```r
shiny::runApp("app")
```

The dashboard shares the notebook's preprocessing and computations. Browse the data, choose tasks and questions, create eight graph types, compare two group means, and step through any Age experiment. In the lab, selecting an official preset loads its fixed draws. Custom simulations are computed on Run. Play, Pause, Previous and Next change the display step, and the seed makes any draw sequence reproducible. The graph generator animates a shuffled data reveal for selected graphs. Its frames describe the analysis, without a chronological interpretation.

`gifski` is optional. It exports GIFs for CI construction and Welch rejection regions. The Shiny playback runs independently. `run_all.R` skips local PDF compilation when a supported TeX installation is unavailable and prepares the Overleaf ZIP.

## Deliverables

| Location | Contents |
|---|---|
| [notebook](notebook) | R Markdown source and executed, self-contained HTML |
| [app](app) | Shiny dashboard and graph generator |
| [data](data) | Supplied CSV, cleaned CSV and official course brief |
| [outputs/figures](outputs/figures) | Vector PDF and 320 DPI PNG for each static graph |
| [outputs/tables](outputs/tables) | Audit, descriptive, hypothesis and individual simulation tables |
| [outputs/results](outputs/results) | Summary, task interpretations and ZIP of downloadable results |
| [outputs/animations](outputs/animations) | Statistical GIFs |
| [report](report) | Academic PDF, LaTeX source, BibTeX and upload-ready ZIP |
| [presentation](presentation) | 30-slide editable PowerPoint, speaker notes and discussion questions |
| [requirements_checklist.md](requirements_checklist.md) | Official requirements mapped to deliverables |
| [validation](validation) | Reproducible statistical checks and review record |

To use Overleaf, create a new project from `report/Overleaf_Project.zip`. Select pdfLaTeX and use `main.tex` at the project root. The ZIP includes all figures, tables and references.

## Data and methods

The `Dataset` field maps 1 to Liver Disease and 2 to No Liver Disease. The source reports 416 and 167 cases respectively. The supplied CSV contains 583 records and one target alongside 10 features. Cleaned data preserve the same rows, with readable names and category labels. Four unknown ratios are retained as missing. Thirteen exact repeats beyond the first occurrence are retained because independent patient IDs are unavailable. Three records with direct bilirubin above total are kept and checked through sensitivity analysis. Conventional presentation units for labs should be read with the caveat in the dictionary. UCI lists no assay unit or reference range.

The Age experiments draw independently with replacement from the valid ages and use Student's t intervals. The fixed seeds are 30701, 30702 and 30703, in experiment order. These sample proportions and unadjusted group differences describe the supplied observational data.

Dataset credit: Ramana, B. and Venkateswarlu, N. (2022), [ILPD (Indian Liver Patient Dataset), UCI Machine Learning Repository](https://doi.org/10.24432/C5D02C), CC BY 4.0.

