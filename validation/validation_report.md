# Automated validation

- R version 4.5.2. Original CSV MD5: 916eda6c3ca1ec22e900e1eac179cc24.
- Confirmed 583 rows, 11 fields including target, class counts 416 and 167, gender counts 441 and 142.
- Confirmed 4 missing ratios, 13 repeated rows beyond first, and 3 direct-above-total inconsistencies.
- Recalculated both Welch tests independently, including differences, t values, degrees of freedom, p-values and intervals.
- Reconstructed independent fixed-seed draws and validated all 70 intervals against one-sample t.test().
- Recalculated observed coverage, interval widths and sample denominators.
- Found 32 distinct figures, each with vector PDF and 320 DPI PNG.
- Found 32 statistical CSV tables.
- Checked notebook section IDs, team details, session output and rendered HTML.
- Checked Overleaf ZIP paths, complete figure inventory, PowerPoint widescreen size and 30 slides with notes.
- Compiled the report with pdfLaTeX and BibTeX and checked the final log for overfull boxes or undefined references.

See review.md for browser checks and document render review.
