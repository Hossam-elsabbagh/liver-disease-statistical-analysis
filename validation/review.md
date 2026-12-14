# Render and dashboard review

## Statistical and document checks

- The supplied CSV and official brief were copied without changes. SHA-256 hashes matched both originals.
- The master build completed successfully. The R Markdown notebook executed to a self-contained HTML with all 25 analysis headings, inline results and figures.
- The 24-page report compiled with pdfLaTeX and BibTeX. The final log contained no overfull boxes or unresolved references. The page renders covered the academic cover, methods, charts, equations, tables and references. Poppler reported a display-font notice for Symbol and rendered all 24 pages.
- All 30 PowerPoint slides rendered in Microsoft PowerPoint. The cover and demonstration slide were opened again after the cover-fill correction to verify team details, readable text and the embedded live dashboard capture. Slide text, layout shapes, notes and result tables are editable. Most statistical charts are embedded high-resolution images.
- Each of the 32 static figures is available as PDF and 320 DPI PNG. Two GIFs show confidence interval construction and Welch rejection regions. The Overleaf ZIP contains the root LaTeX file, bibliography, figures and generated tables.

## Dashboard checks

- The final Playwright walkthrough passed with no browser console errors. It opened all nine pages and confirmed dataset browsing, search, sorting, pagination, exploratory filtering, selection of the research questions and both official Welch results.
- All eight graph types produced populated Plotly traces. Browser checks covered generation, incompatible selections, empty filters, reset, progressive reveals, filtered results and chart and summary downloads. Dynamic tables were retested after correcting stale columns when switching questions.
- The interval laboratory was tested with all three official presets and custom inputs, including an invalid sample size. Browser checks confirmed Next, Previous, Play, Pause, Reset, comparison mode, summary CSV and chart PNG.
- The seven deliverable links downloaded the real generated files in Playwright. Both themes were exercised. The overview and interval lab fit at 390 pixels after the responsive charts finished resizing.
- Rscript validation/validate_dashboard.R passed. The reactive checks independently exercised subgroup selection, questions, graph types, invalid inputs, official and custom tests, simulation presets and stable draws across playback and speed changes.

See [validation_report.md](validation_report.md) for independent checks of the statistical formulas, report build and artifact inventory.

