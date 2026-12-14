# Official assessment requirements

The supplied course brief is the primary source. Part 1 and Part 2 require commentary and at least one appropriate visualization per analysis. Part 3 requires selection and rationale, hypotheses, numerical results, and a decision. Part 4 requires a single variable, the specified sizes and repetitions, and interpretation of coverage and interval width.

| Part | Weight | Evidence |
|---|---:|---|
| 1 Exploratory analysis | 10% | Ten analyses |
| 2 Answering questions | 10% | Five assigned questions and five additional questions |
| 3 Hypothesis testing | 10% | Two mean contrasts |
| 4 Simulation | 10% | Three experiments using Age |
| 5 Documentation | 10% | Notebook and code-free academic report |
| 6 Presentation and discussion | 50% | Editable PPTX, notes and discussion preparation |

## Numbered analyses

Notebook headings and report subsections carry the IDs below. Results are under `outputs/tables/` and `outputs/results/`. Static graphs are under `outputs/figures/partN/`, in both PDF and PNG. The shared R validation enumerates the deliverables and checks the hypotheses, group sizes, interval formulas and simulation counts.

| Official ID | Requirement / notebook section | Statistical result | Figure filename | Report section | Slide | Dashboard | Validation |
|---|---|---|---|---|---:|---|---|
| 1.1 | Total bilirubin | task_1_1.csv | task_1_1.pdf | Exploratory analysis / 1.1 | 7 | Exploratory analysis | R output and figure checked |
| 1.2 | Age | task_1_2.csv | task_1_2.pdf | Exploratory analysis / 1.2 | 8 | Exploratory analysis | R output and figure checked |
| 1.3 | ALT | task_1_3.csv | task_1_3.pdf | Exploratory analysis / 1.3 | 9 | Exploratory analysis | R output and figure checked |
| 1.4 | Albumin | task_1_4.csv | task_1_4.pdf | Exploratory analysis / 1.4 | 10 | Exploratory analysis | R output and figure checked |
| 1.5 | Disease share | task_1_5.csv | task_1_5.pdf | Exploratory analysis / 1.5 | 6 | Exploratory analysis | R output and figure checked |
| 1.6 | Albumin distribution | task_1_6.csv | task_1_6.pdf | Exploratory analysis / 1.6 | 10 | Exploratory analysis | R output and figure checked |
| 1.7 | A/G ratio | task_1_7.csv | task_1_7.pdf | Exploratory analysis / 1.7 | 26 | Exploratory analysis | R output and figure checked |
| 1.8 | Gender and disease | task_1_8.csv | task_1_8.pdf | Exploratory analysis / 1.8 | 11 | Exploratory analysis | R output and figure checked |
| 1.9 | ALT and AST | task_1_9.csv | task_1_9.pdf | Exploratory analysis / 1.9 | 12 | Exploratory analysis | R output and figure checked |
| 1.10 | Age and albumin | task_1_10.csv | task_1_10.pdf | Exploratory analysis / 1.10 | 26 | Exploratory analysis | R output and figure checked |
| 2.1.1 | Total bilirubin and disease | task_2_1_1.csv | task_2_1_1.pdf | Research questions / 2.1.1 | 7 | Research questions | R output and figure checked |
| 2.1.2 | Direct bilirubin and ALP | task_2_1_2.csv | task_2_1_2.pdf | Research questions / 2.1.2 | 12 | Research questions | R output and figure checked |
| 2.1.3 | Gender and disease | task_2_1_3.csv | task_2_1_3.pdf | Research questions / 2.1.3 | 11 | Research questions | R output and figure checked |
| 2.1.4 | Age and proteins | task_2_1_4.csv | task_2_1_4.pdf | Research questions / 2.1.4 | 27 | Research questions | R output and figure checked |
| 2.1.5 | Laboratory profiles | task_2_1_5.csv | task_2_1_5.pdf | Research questions / 2.1.5 | 14 | Research questions | R output and figure checked |
| 2.2.1 | Age and ALT | task_2_2_1.csv | task_2_2_1.pdf | Research questions / 2.2.1 | 13 | Research questions | R output and figure checked |
| 2.2.2 | Albumin and total protein | task_2_2_2.csv | task_2_2_2.pdf | Research questions / 2.2.2 | 13 | Research questions | R output and figure checked |
| 2.2.3 | AST by gender | task_2_2_3.csv | task_2_2_3.pdf | Research questions / 2.2.3 | 28 | Research questions | R output and figure checked |
| 2.2.4 | ALP by disease | task_2_2_4.csv | task_2_2_4.pdf | Research questions / 2.2.4 | 9 | Research questions | R output and figure checked |
| 2.2.5 | Age and gender strata | task_2_2_5.csv | task_2_2_5.pdf | Research questions / 2.2.5 | 27 | Research questions | R output and figure checked |
| 3.1 | Mean bilirubin contrast | welch_results.csv | task_3_1.pdf | Hypothesis testing / 3.1 | 16 | Hypothesis tests | R output and figure checked |
| 3.2 | Mean albumin contrast | welch_results.csv | task_3_2.pdf | Hypothesis testing / 3.2 | 17 | Hypothesis tests | R output and figure checked |
| 4.1 | 25 intervals at n=15 | task_4_1.csv | task_4_1.pdf | Confidence interval simulation / 4.1 | 19, 21, 29 | Confidence intervals | R output and figure checked |
| 4.2 | 25 intervals at n=100 | task_4_2.csv | task_4_2.pdf | Confidence interval simulation / 4.2 | 19, 20, 29 | Confidence intervals | R output and figure checked |
| 4.3 | 20 intervals at n=10 | task_4_3.csv | task_4_3.pdf | Confidence interval simulation / 4.3 | 19, 20, 30 | Confidence intervals | R output and figure checked |

## Documentation and presentation

| Official requirement | Location | Validation |
|---|---|---|
| Part 5 notebook comments and Markdown | Notebook code, headings, technical explanations and session information | Executed HTML and source |
| Part 5 data cleaning and preprocessing | Notebook data-loading, understanding and cleaning sections | Audit and missingness tables |
| Part 5 visualizations and functions | Notebook 1.1–4.3 and shared R code | Task and figure inventory |
| Part 5 PDF introduction, source and objectives | Report introduction, problem statement and dataset sections | Compiled PDF and Overleaf source |
| Part 5 PDF collection, cleaning and analytical approach | Report preprocessing and methodology sections | Compiled PDF and R tables |
| Part 5 PDF challenges, limitations and assumptions | Report challenges and limitations sections | Compiled PDF |
| Part 5 PDF high-level findings and captions | Report sections 6–12 and supplementary exhibits | Captioned task figures |
| Part 6 slides and discussion | PPTX slides 1–30, speaker notes and discussion preparation | Editable text/tables and notes; presentation checks in validation report |
| Additional Shiny enhancement | Nine navigation sections, graph builder and simulation lab | Browser check results in validation folder |

See [validation/validation_report.md](validation/validation_report.md) and [validation/review.md](validation/review.md) for the executed validation results.

