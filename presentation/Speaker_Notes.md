# Speaker notes

Allow roughly 12-15 minutes for the main talk and live demonstration.
Slides 26-30 are discussion backup. Alternate speakers at slides 7, 15 and 21.

## 01 Liver Disease in Routine Blood Tests

**Presenter** Hossam Elsabbagh

Introduce the team and scope. We study an observational sample with descriptive statistics, Welch mean comparisons and an Age interval simulation.

## 02 What changes across recorded disease status?

**Presenter** Hossam Elsabbagh

Situate the study in routine blood markers. Lead with the results. Reject H0. Liver Disease minus No Liver Disease = 3.022, 95% CI [2.317, 3.727]. Welch t(454.1) = 8.422, p = 4.91e-16. Reject H0. Liver Disease minus No Liver Disease = -0.284, 95% CI [-0.425, -0.142]. Welch t(307.3) = -3.948, p = 9.77e-05.

## 03 Description, inference and simulation

**Presenter** Hossam Elsabbagh

Walk the audience through the three parts of the argument. Explain that the profile groupings summarize patterns in the available records.

## 04 Eleven columns from 583 records

**Presenter** Hossam Elsabbagh

UCI reports 416 disease labels and 167 no-disease labels. The class counts match raw codes 1 and 2. Reported ages above 89 are listed as 90.

## 05 All 583 records were retained

**Presenter** Hossam Elsabbagh

Preserve the original file. Leave four missing A/G ratios unfilled. Verify the direct-above-total pattern in a specific sensitivity analysis. Exact repeats might be distinct observations without IDs. Extremes can affect means.

## 06 Recorded liver disease accounts for 71% of rows

**Presenter** Hossam Elsabbagh

Liver Disease: 416/583 (71.4%). No Liver Disease: 167/583 (28.6%). The result is a sample proportion and should not be generalized.

## 07 The bilirubin gap is visible in both summaries

**Presenter** Mohamed Islam

Liver Disease mean 4.16, median 1.40, SD 7.14 (n=416). No Liver Disease mean 1.14, median 0.80, SD 1.00 (n=167). Disease share was 58.6% (n=220) in the lowest band and 94.4% (n=144) in the highest band. The log axis reduces visual compression. The diamond is the raw mean.

## 08 The disease group is older on average

**Presenter** Mohamed Islam

Liver Disease mean 46.15, median 46.00, SD 15.65 (n=416). No Liver Disease mean 41.24, median 40.00, SD 17.00 (n=167). Compare the overlap and distinguish mean from median.

## 09 ALT and alkaline phosphatase are right-skewed

**Presenter** Mohamed Islam

Liver Disease mean 99.61, median 41.00, SD 212.77 (n=416). No Liver Disease mean 33.65, median 27.00, SD 25.06 (n=167). Liver Disease mean 319.01, median 229.00, SD 268.31 (n=416). No Liver Disease mean 219.75, median 186.00, SD 140.99 (n=167). The log display retains the extreme values.

## 10 Mean albumin is lower in the disease group

**Presenter** Mohamed Islam

Liver Disease mean 3.06, median 3.00, SD 0.79 (n=416). No Liver Disease mean 3.34, median 3.40, SD 0.78 (n=167). Mean 3.14, median 3.10, SD 0.80, central half 2.60 to 3.80 (n=583). Discuss the distribution of albumin across the whole dataset.

## 11 The recorded disease share is higher among men

**Presenter** Mohamed Islam

Male 73.5% versus female 64.8%, a difference of 8.7 percentage points (ratio 1.13). Use 441 and 142 as within-gender denominators. Mention selection and case-mix differences.

## 12 Enzyme pairs illustrate monotonic association

**Presenter** Mohamed Islam

The association is positive. Spearman rho = 0.774 (n=583). All pairs: Spearman rho = 0.368 (n=583). Consistency check: Spearman rho = 0.368 (n=580). Spearman rho uses ranks and is easier to interpret with skew and extreme values.

## 13 Age, proteins and enzyme distributions

**Presenter** Mohamed Islam

Spearman rho = -0.068 (n=583). Spearman rho = 0.779 (n=583). The appendix covers AST by gender and liver disease by age and gender.

## 14 Bilirubin, ALT and albumin define four profiles

**Presenter** Mohamed Islam

Define disjoint groups using sample medians: TB > 1.00, ALT > 35.00 and albumin <= 3.10. Summarize age and AST within profiles. The joint high-TB/high-ALT and lower-albumin group held 121 records with 90.9% recorded disease. The neither-high group held 211 with 55.0%. These cutoffs are the medians of the supplied sample.

## 15 Welch compares two independent-group means

**Presenter** Ammar Ahmed

State the hypotheses and group order. Separate variance estimates address the marked bilirubin SD difference. Large groups support approximate t inference. Unknown patient IDs limit the independence check.

## 16 Total bilirubin mean differs across the two groups

**Presenter** Ammar Ahmed

Reject H0. Liver Disease minus No Liver Disease = 3.022, 95% CI [2.317, 3.727]. Welch t(454.1) = 8.422, p = 4.91e-16. The observed data support a difference in mean total bilirubin under the independent-group assumptions. The shaded rejection and p-value regions are from the Welch reference t curve.

## 17 Albumin mean differs across the two groups

**Presenter** Ammar Ahmed

Reject H0. Liver Disease minus No Liver Disease = -0.284, 95% CI [-0.425, -0.142]. Welch t(307.3) = -3.948, p = 9.77e-05. The observed data support a difference in mean albumin under the independent-group assumptions. The shaded rejection and p-value regions are from the Welch reference t curve.

## 18 A known empirical mean anchors the simulation

**Presenter** Ammar Ahmed

Use all valid Age records as the population, then draw with replacement. Each draw estimates its own SD and uses a Student t critical value. Population mean: 44.746 years.

## 19 Seventy intervals across three experiments

**Presenter** Ammar Ahmed

4.1 covered 23 of 25. 4.2 covered 25 of 25. 4.3 covered 18 of 20

## 20 Bigger draws give narrower intervals

**Presenter** Ammar Ahmed

Observed coverage: 92.0%, 100.0%, 90.0% in experiment order. The observed coverage difference is not guaranteed by larger n. Explain the square-root relationship.

## 21 Follow the next confidence interval

**Presenter** Abdelrahman Elsayed

Open the Confidence Interval Laboratory, apply official preset 4.1, advance one sample, then play and pause. Show the sample values, interval endpoints and running coverage.

## 22 Bilirubin, albumin and uncertainty

**Presenter** Abdelrahman Elsayed

Summarize the direction and precision of the two mean contrasts. The correlations and profiles are descriptive. Tie the simulation to repeated-sampling interpretation.

## 23 Interpret the results within the sample

**Presenter** Abdelrahman Elsayed

Explain that disease status can reflect the same markers analyzed. Describe selection bias, potential confounding, unknown repeat records, missing ratios and the lack of a causal interpretation.

## 24 Averages differ while distributions overlap

**Presenter** Abdelrahman Elsayed

Close by distinguishing significant group mean differences from individual diagnostic utility. The simulation makes the behavior of a confidence interval visible.

## 25 Questions and discussion

**Presenter** Abdelrahman Elsayed

Invite questions about choice of Welch over pooled t or Z, sample selection, and why observed coverage can be above or below 95%. Use the appendix to pull up the relevant chart.

## 26 Albumin-to-globulin ratio and age trends

**Presenter** Team

Liver Disease mean 0.91, median 0.90, SD 0.33 (n=414). No Liver Disease mean 1.03, median 1.00, SD 0.29 (n=165). Liver Disease: Spearman rho = -0.271 (n=416). No Liver Disease: Spearman rho = -0.199 (n=167). Four missing A/G ratios affect that task only.

## 27 Age trends and subgroup comparisons

**Presenter** Team

Albumin: Spearman rho = -0.261 (n=583). Total protein: Spearman rho = -0.174 (n=583). The highest share was 77.4% among male records aged 55 and older (n=146). Discuss small cells and unadjusted comparisons.

## 28 AST by recorded gender

**Presenter** Team

Female mean 69.04, median 30.00, SD 127.77 (n=142). Male mean 123.07, median 46.00, SD 323.22 (n=441). Discuss the long tails and why the box-plot diamond and median can diverge.

## 29 Intervals for draws of 15 and 100

**Presenter** Team

Compare the same vertical reference mean against both sets of intervals. Use the numeric mean-width comparison on slide 20.

## 30 Intervals for draws of 10 and sample means

**Presenter** Team

Point out the two missed intervals at n=10 and compare the center and spread of the sample means across all designs.

Source: https://doi.org/10.24432/C5D02C
