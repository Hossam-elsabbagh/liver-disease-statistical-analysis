# Discussion preparation

**Why use ILPD?** It pairs routine laboratory measurements with recorded liver disease status and permits descriptive comparisons, mean inference and repeatable sampling from a real dataset.

**Which variables matter most in the presentation?** Total bilirubin represents overall measured bilirubin and direct bilirubin is its direct fraction. ALT, AST and ALP are enzyme activities. Albumin is one component of total protein. The A/G ratio summarizes albumin relative to globulin.

**Why show both boxes and means?** A box summarizes quartiles and its line is a median. The mean diamond answers questions about arithmetic averages. For bilirubin and enzymes, the log axis reduces visual crowding. The arithmetic means are computed on the original scale.

**Why calculate gender percentages within each group?** The sample contains 441 men and 142 women. The within-group comparisons are 324/441 (73.5%) and 92/142 (64.8%), respectively.

**How did you handle missing values?** Four A/G ratios were missing. We used the 579 available ratios and retained the 583 rows for tasks with complete fields. No ratio was imputed.

**What about repeated rows and unusual measurements?** There are 13 exact repeats after the first occurrence and no patient IDs. We retained the records and checked the mean tests after excluding the repeats. Three direct bilirubin values exceed their total. The direct bilirubin–ALP analysis reports an additional correlation excluding these three records.

**Why use Spearman for ALT and AST?** Both are skewed, with large high-end values. Spearman compares ranks, so a particularly high enzyme measurement has less leverage than it would in a raw-scale Pearson correlation.

**Why use t rather than Z?** The population standard deviations are unknown. We estimate them from the groups and account for their uncertainty using a t reference distribution.

**What makes Welch different from pooled t?** Welch uses a separate estimate of each group's variance and adjusts effective degrees of freedom. The observed bilirubin SDs are 7.145 and 1.004. A common variance assumption would be difficult to justify.

**What were the two results?** With liver disease minus no liver disease, the bilirubin estimate was +3.022 mg/dL with 95% CI [2.317, 3.727] and p = 4.91 × 10⁻¹⁶. Albumin was −0.284 g/dL with 95% CI [−0.425, −0.142] and p = 9.77 × 10⁻⁵. We rejected both null hypotheses at 0.05.

**What does the p-value mean?** Under the null model and its assumptions, it is the probability of getting a statistic at least as extreme as observed in the relevant tail or tails.

**Why 0.05?** It is specified for official claim 3.1, and we apply it per test to the additional albumin claim. It is the nominal long-run false rejection rate when the corresponding null is true and assumptions hold.

**What is the difference between statistical and practical significance?** The tests quantify evidence for a mean difference. The magnitude, uncertainty and overlapping patient distributions matter when deciding whether that difference is relevant for a particular clinical question.

**Does 95% confidence mean the observed interval has a 95% probability of containing the mean?** Under the frequentist interpretation, a fixed interval either covers the fixed mean or misses it. The level describes repetition of the sampling and interval procedure under its assumptions.

**What is empirical coverage?** The fraction of simulated intervals containing the known mean of all 583 recorded ages, 44.746 years. Coverage was 23/25 (92%) at n=15, 25/25 (100%) at n=100 and 18/20 (90%) at n=10.

**Why did larger samples give narrower intervals?** The standard error divides the sample SD by the square root of n. Average widths were 16.65, 6.50 and 21.55 years at n=15, n=100 and n=10.

**Why did coverage differ from 95%?** There are only 20 or 25 draws per experiment. Random variation in sample means and SDs produces different fractions. A 100% result in 25 draws does not guarantee the same coverage on repetition.

**Does this show causality or national prevalence?** Clinical associations may reflect selection, confounding or markers used in the disease label. These regional observational records do not establish causality or population prevalence.

**How does playback work?** When a configuration is run, R samples all draws using the selected seed and calculates all intervals. Playback reveals a stable prefix of those results. Stepping or changing speed leaves the observations intact.

