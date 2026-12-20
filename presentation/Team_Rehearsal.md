# Liver Disease in Routine Blood Tests

DSAI 307  /  Zewail City  /  Team rehearsal

Suggested duration is 12 minutes including the demonstration. Use slides 26–30 for follow-up questions. Pause after each question and let the audience look at the chart before explaining it.

## 00:00–02:00    Hossam Elsabbagh    /    Slides 1–6

Can a blood marker differ clearly between groups and still leave us uncertain about a single patient? We studied 583 records from Andhra Pradesh. Of these, 416 carried a liver disease label. That gives us 71.4% in this dataset. Patient selection limits how far we can generalize that percentage.

We kept all records. Only four albumin-to-globulin ratios were missing, so that analysis uses 579 observations. We also checked whether our findings changed when we excluded 13 exact repeats.

Mohamed will show why the average alone can be misleading.

## 02:00–05:30    Mohamed Islam    /    Slides 7–14

Look at the diamond and the line inside each box. Average bilirubin was 4.16 in the disease group and 1.14 in the comparison group. The medians were much closer at 1.40 and 0.80. A few very high measurements pull the first average up.

The disease group averaged about five years older. ALT and alkaline phosphatase were higher, while albumin was lower. The disease label appeared in 73.5% of male and 64.8% of female records. The data cannot tell us what caused that gap.

ALT and AST tended to rise together, with a rank correlation of 0.77. Direct bilirubin and alkaline phosphatase showed a weaker relationship at 0.37. Age showed little association with ALT. Albumin tracked total protein closely, partly because it contributes to total protein.

Our high-bilirubin, high-ALT and lower-albumin profile included 110 disease records out of 121. Reverse the question and the profile captures only 110 of 416 disease records. That distinction matters when interpreting the 90.9% figure.

How precisely can we estimate the differences we saw? Ammar will take us through the two tests.

## 05:30–09:00    Ammar Ahmed    /    202300877    /    Slides 15–20

### Slide 15    Define the contrast

For both markers, I subtract the comparison group mean from the disease group mean. The null hypothesis is a difference of zero. The alternative allows a difference in either direction. We use a 5% significance level for each test.

Why Welch? The bilirubin standard deviations are 7.14 and 1.00, and the groups contain 416 and 167 records. Welch estimates each variance separately. It still assumes independent observations, which we cannot verify without patient identifiers.

### Slides 16–17    Show both intervals

For bilirubin, the estimated difference was positive 3.022. The 95% interval runs from 2.317 to 3.727. For albumin, the estimate was negative 0.284, with an interval from negative 0.425 to negative 0.142. Both intervals exclude zero, so we reject both null hypotheses. We chose the albumin question after seeing the data, so it needs independent confirmation.

The boxes show variation among individual records. The tests measure uncertainty in the difference between averages. That is why the boxes can overlap even when the difference is statistically significant.

### Slides 18–20    Separate precision from coverage

We treated all recorded ages as the population. We know its mean is 44.746 years. We drew ages with replacement and calculated each interval using the sample mean, its estimated standard error and a critical t value.

At 15 observations, 23 out of 25 intervals contained the mean. At 100, all 25 did. The average width fell from 16.65 to 6.50 years, about a 61% reduction. At 10 observations, 18 of 20 intervals covered the mean, with an average width of 21.55 years.

More observations per sample improve precision. More repetitions help us estimate long-run coverage. Abdelrahman will show what an actual miss looks like.

## 09:00–12:00    Abdelrahman Elsayed    /    Slides 21–25

Open preset 4.1 in the interval lab. Advance to sample 7. If the dashboard is unavailable, use slide 29 or the task 4.1 chart in the report.

Watch how the estimate and endpoints change while the reference mean stays fixed. Sample 7 spans 46.16 to 57.44 years, entirely above 44.746. Sample 20 spans 28.31 to 38.36, entirely below it. Both count as misses.

To return to our opening question, the groups differ in their average bilirubin and albumin levels. Individual values still overlap. Records may repeat, and the labels may reflect the tests we examined. Our analysis describes this group of patients. Predicting an individual outcome would require separate validation.

## Discussion cues

- **Could repeated rows drive the results?** Removing 13 repeats changes the bilirubin gap to +3.105 and the albumin gap to −0.293. Both decisions hold.
- **Why did all 25 intervals cover?** If independent intervals had exactly 95% coverage, the probability of 25 successes would be 0.95 raised to 25, about 28%. Actual coverage depends on the age distribution.
- **What defines the profile?** Total bilirubin above 1.00, ALT above 35 and albumin at or below 3.10. These are sample medians. The profile includes only 26.4% of disease records.
- **Why Spearman?** Ranks capture monotonic patterns and reduce the influence of extreme magnitudes. Excluding three records with direct bilirubin above total changed the ALP correlation from 0.3678 to 0.3681.
- **Does age explain the gender difference?** Male percentages are higher in all three age bands. The oldest female group contains only 30 records, and broad bands leave room for confounding.
- **Where are the extra visuals?** Slide 26 covers the A/G ratio and age trends. Slide 27 shows proteins and age strata. Slide 28 compares AST by gender. Slides 29–30 show the three interval experiments.

