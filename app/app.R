library(shiny)
library(bslib)
library(DT)
library(plotly)

root <- normalizePath(if (file.exists("../R/load_project.R")) ".." else ".", winslash = "/")
source(file.path(root, "R", "load_project.R"))
prepared <- load_project(root)
source(file.path(root, "app", "graph_generator.R"))
data <- prepared$data
exploratory <- explore(data)
questions <- research(data)
tests <- official_tests(data)
simulations <- official_simulations(data)
official_comparison <- summarize_simulations(simulations)
rates <- disease_distribution(data)
by_gender <- disease_rates(data, "gender")
numeric_choices <- setNames(measurements, variable_label(measurements, FALSE))
axis_choices <- setNames(field_names, variable_label(field_names, FALSE))
group_choices <- c("No grouping" = "", "Gender" = "gender", "Disease status" = "disease")
age_range <- range(data$age, na.rm = TRUE)
choose_task <- function(x) setNames(names(x), vapply(x, function(y) paste(y$id, y$title), ""))
download_files <- c(
  notebook = "notebook/Liver_Disease_Analysis.Rmd", html = "notebook/Liver_Disease_Analysis.html",
  report = "report/Liver_Disease_Report.pdf", slides = "presentation/Liver_Disease_Presentation.pptx",
  overleaf = "report/Overleaf_Project.zip", cleaned = "data/cleaned_data.csv",
  results = "outputs/results/Statistical_Results.zip")
download_labels <- c(notebook = "R Markdown notebook", html = "Executed HTML notebook", report = "Academic PDF report",
                     slides = "PowerPoint presentation", overleaf = "Overleaf project", cleaned = "Cleaned dataset",
                     results = "Statistical tables and results")
nav_labels <- c(overview = "Overview", dataset = "Dataset explorer", exploration = "Exploratory analysis",
                questions = "Research questions", generator = "Graph generator", tests = "Hypothesis tests",
                simulation = "Confidence intervals", conclusions = "Results and conclusions", files = "Deliverables")
nav_icons <- setNames(c("house", "table", "chart-column", "circle-question", "sliders",
                       "flask", "chart-line", "list-check", "folder-open"), names(nav_labels))
nav_groups <- list("Study" = c("overview", "dataset", "exploration", "questions"),
                   "Statistical tools" = c("generator", "tests", "simulation"),
                   "Project" = c("conclusions", "files"))

decorative_icon <- function(name) {
  glyph <- icon(name)
  glyph$attribs[["aria-hidden"]] <- "true"
  glyph
}

navigation_group <- function(label, sections) {
  div(class = "nav-group",
      tags$p(class = "nav-group-label", label),
      lapply(sections, function(id) {
        actionLink(paste0("nav_", id), nav_labels[[id]], icon = decorative_icon(nav_icons[[id]]),
                   "aria-current" = if (id == "overview") "page" else NULL)
      }))
}

section_head <- function(title, detail = NULL, tag = NULL) {
  tags$header(class = "page-heading", if (!is.null(tag)) tags$p(class = "kicker", tag),
              h1(title), if (!is.null(detail)) tags$p(class = "lede", detail))
}
panel <- function(title, ..., subtitle = NULL, class = "") {
  tags$section(class = paste("panel", class), h2(title),
               if (!is.null(subtitle)) p(class = "caption", subtitle), ...)
}
actions <- function(...) div(class = "actions", ...)
split_panel <- function(controls, content) div(class = "workspace", div(class = "controls", controls), div(class = "workspace-result", content))
metric <- function(label, value, note = NULL, icon_name = NULL) {
  div(class = "metric",
      if (!is.null(icon_name)) span(class = "metric-icon", "aria-hidden" = "true", icon(icon_name)),
      span(class = "metric-label", label), strong(value),
      if (!is.null(note)) tags$small(note))
}
widget <- function(id, height = "380px") plotlyOutput(id, height = height)
takeaway <- function(result, note = NULL) div(class = "takeaway", strong(result), if (!is.null(note)) p(note))
alt_choices <- c("Two-sided: difference" = "two.sided", "One-sided: first group greater" = "greater",
                 "One-sided: first group smaller" = "less")

ui <- fluidPage(
  theme = bs_theme(version = 5, primary = "#0067ce"),
  title = project_title,
  tags$head(
    tags$link(rel = "stylesheet", href = "styles.css"),
    tags$link(rel = "icon", href = "data:,"),
    tags$script(HTML("Shiny.addCustomMessageHandler('section-active', function(id) {
      const activeLink = document.getElementById('nav_' + id);
      if (!activeLink) return;
      document.querySelector('.project-nav [aria-current]')?.removeAttribute('aria-current');
      activeLink.setAttribute('aria-current', 'page');
      document.getElementById('current-section').textContent = activeLink.textContent.trim();
      requestAnimationFrame(function() {
        const heading = document.querySelector('.main > .tabbable > .tab-content > .tab-pane.active h1')
          || document.querySelector('.main .tab-pane.active h1');
        if (heading) { heading.tabIndex = -1; heading.focus({preventScroll:true}); }
        const nav = document.querySelector('.project-nav');
        const viewport = nav.getBoundingClientRect();
        const link = activeLink.getBoundingClientRect();
        if (link.left < viewport.left) nav.scrollLeft += link.left - viewport.left - 8;
        else if (link.right > viewport.right) nav.scrollLeft += link.right - viewport.right + 8;
        window.scrollTo({top: 0, behavior: 'instant'});
      });
    });"))
  ),
  tags$a(class = "skip", href = "#main", "Skip to content"),
  div(class = "shell", "data-lg-role" = "stage",
    tags$aside(class = "sidebar",
      div(class = "identity",
          span(class = "identity-icon", "aria-hidden" = "true", icon("wave-square")),
          div(strong("Liver Study"), tags$small("DSAI 307"))),
      tags$nav(class = "project-nav", "aria-label" = "Dashboard sections",
               lapply(names(nav_groups), function(label) navigation_group(label, nav_groups[[label]]))),
      div(class = "sidebar-foot",
          span(class = "school-icon", "aria-hidden" = "true", icon("graduation-cap")),
          div(strong("Zewail City"), tags$small("Fall 2026")))),
    div(class = "workspace-shell",
      tags$header(class = "topbar glass", "data-lg-role" = "dock",
        div(class = "topbar-inner",
            div(class = "location",
                span(class = "mobile-icon", "aria-hidden" = "true", icon("wave-square")),
                span(class = "location-root", "Liver Study"),
                span(class = "location-separator", "aria-hidden" = "true", icon("chevron-right")),
                strong(id = "current-section", "Overview")),
            div(class = "topbar-actions",
                tags$a(class = "source-link", href = dataset_url, target = "_blank", rel = "noopener",
                       span("UCI dataset"), span("aria-hidden" = "true", icon("arrow-up-right-from-square"))),
                input_dark_mode(id = "theme_mode", mode = "light")))),
      tags$main(id = "main", class = "main", tabindex = "-1",
        navset_hidden(id = "active",
          nav_panel_hidden("overview",
            tags$section(class = "hero", "data-lg-role" = "focus",
              tags$img(class = "hero-media", src = "blood-sample-study.webp", alt = "",
                       width = 1200, height = 900, fetchpriority = "high"),
              div(class = "hero-copy",
                  p(class = "kicker", "DSAI 307 · Statistical inference"),
                  h1(project_title),
                  p(class = "hero-description",
                    "Explore the Indian Liver Patient Dataset through routine blood tests, group comparisons, and confidence intervals."),
                  actions(actionButton("hero_sim", "Open interval lab", class = "btn-hero", icon = decorative_icon("arrow-right")),
                          actionButton("hero_data", "Explore the dataset", class = "btn-hero-secondary"))),
              div(class = "hero-summary glass",
                  span(class = "hero-caption", "Recorded liver disease"),
                  div(class = "hero-summary-reading",
                      strong(class = "hero-number", pct(rates$Proportion[1])),
                      span(paste(rates$n[1], "of", sum(rates$n), "records"))),
                  div(class = "hero-bar", "aria-hidden" = "true",
                      span(style = paste0("width:", 100 * rates$Proportion[1], "%"))),
                  div(class = "hero-key", span("Liver disease"), span("No liver disease")))),
            tags$section(class = "overview-stats", "data-lg-role" = "rail",
              h2("Study at a glance"),
              div(class = "metrics overview-metrics",
                  metric("Patient records", nrow(data), "From the ILPD dataset", "users"),
                  metric("Variables", ncol(data), "10 features + disease status", "table-columns"),
                  metric("Mean age", tagList(fmt(mean(data$age, na.rm = TRUE), 1),
                                            span(class = "metric-unit", "years")), "Among valid ages", "calendar-days"),
                  metric("Gender distribution", tagList(sum(data$gender == "Male"),
                                                        span(class = "metric-unit", "men")),
                         paste(sum(data$gender == "Female"), "women"), "user-group"))),
            div(class = "pair overview-details",
              panel("Study objectives", tags$ul(
                tags$li("Describe routine laboratory measures by recorded outcome."),
                tags$li("Test mean differences in total bilirubin and albumin."),
                tags$li("Compare confidence interval width and coverage across sample sizes."))),
              panel("Project team", tags$dl(class = "team", lapply(seq_len(nrow(team)),
                function(i) tagList(tags$dt(team$Student[i]), tags$dd(team$ID[i]))))))),
        nav_panel_hidden("dataset",
          section_head("Dataset explorer", "Search the supplied records and see how each variable was checked.", "Indian Liver Patient Dataset"),
          panel("Data quality", div(class = "metrics mini", metric("Original records", nrow(prepared$raw)),
                  metric("Cleaned records", nrow(data)), metric("Missing cells", sum(is.na(data))),
                  metric("Exact repeats", sum(duplicated(prepared$raw)))), p(unit_note),
                actions(downloadButton("dataset_cleaned", "Download cleaned CSV"))),
          navset_card_tab(
            nav_panel("Patient records", DTOutput("data_table")),
            nav_panel("Data dictionary", DTOutput("dictionary")),
            nav_panel("Missing values", DTOutput("missing_table")),
            nav_panel("Descriptive statistics", DTOutput("describe_table")),
            nav_panel("Audit", DTOutput("audit_table")))),
        nav_panel_hidden("exploration",
          section_head("Exploratory analysis", "Ten views of the sample with means, spread and effective sample sizes.", "Part 1"),
          split_panel(panel("Choose an analysis",
                            selectInput("eda_id", "Task", choose_task(exploratory), selectize = FALSE),
                            selectInput("eda_group", "Disease status", c("All", disease_levels), selectize = FALSE),
                            downloadButton("eda_download", "Download graph")),
                      panel("Analysis", uiOutput("eda_note"), widget("eda_plot"), DTOutput("eda_table")))),
        nav_panel_hidden("questions",
          section_head("Research questions", "Five assigned questions and five additional questions about associations within the sample.", "Part 2"),
          split_panel(panel("Choose a question", selectInput("question_id", "Question", choose_task(questions), selectize = FALSE)),
                      panel("Evidence", uiOutput("question_note"), widget("question_plot"), DTOutput("question_table")))),
        nav_panel_hidden("generator",
          section_head("Graph generator", "Choose variables and filters, then generate or animate a graph."),
          split_panel(panel("Graph controls",
             selectInput("gen_type", "Graph type", graph_types, selectize = FALSE),
             selectInput("gen_x", "X variable", axis_choices, "total_bilirubin", selectize = FALSE),
             conditionalPanel("['Scatter plot','Box plot','Violin plot','Mean comparison'].includes(input.gen_type)",
                              selectInput("gen_y", "Y variable", numeric_choices, "alt", selectize = FALSE)),
             selectInput("gen_group", "Grouping variable", group_choices, "disease", selectize = FALSE),
             selectInput("gen_gender", "Gender filter", c("All", levels(data$gender)), selectize = FALSE),
             selectInput("gen_disease", "Disease-status filter", c("All", disease_levels), selectize = FALSE),
             sliderInput("gen_age", "Age range", age_range[1], age_range[2], age_range, step = 1),
             conditionalPanel("input.gen_type === 'Histogram'", sliderInput("gen_bins", "Histogram bins", 5, 60, 25)),
             conditionalPanel("input.gen_type === 'Scatter plot'", checkboxInput("gen_trend", "Show fitted trend")),
             selectInput("gen_indicator", "Mean or median marker", c("None", "Mean", "Median"), selectize = FALSE),
             actions(actionButton("generate", "Generate graph", class = "btn-primary"), actionButton("gen_reset", "Reset filters"))),
             panel("Generated graph", uiOutput("gen_status"), widget("gen_plot"),
               actions(actionButton("gen_animate", "Animate graph", icon = decorative_icon("play")),
                       actionButton("gen_pause", "Pause"), downloadButton("gen_download", "Download graph"),
                       downloadButton("gen_csv", "Download summary")),
               DTOutput("gen_table")))),
        nav_panel_hidden("tests",
          section_head("Hypothesis testing laboratory", "Compare two independent group means using Welch\u2019s t-test.", "Part 3"),
          split_panel(panel("Test controls",
              selectInput("test_mode", "Result set", c("Official 3.1 \u2014 Total bilirubin" = "3.1",
                          "Official 3.2 \u2014 Albumin" = "3.2", "Custom Welch test" = "custom"), selectize = FALSE),
              conditionalPanel("input.test_mode === 'custom'",
                selectInput("test_var", "Numerical variable", numeric_choices, "total_bilirubin", selectize = FALSE),
                selectInput("test_group", "Grouping variable", group_choices[-1], "disease", selectize = FALSE),
                selectInput("test_alpha", "Significance level", c("0.01" = .01, "0.05" = .05, "0.10" = .10),
                            .05, selectize = FALSE),
                selectInput("test_alt", "Alternative", alt_choices, selectize = FALSE),
                actionButton("test_run", "Run test", class = "btn-primary")),
              p(class = "caption", "Official tests are two-sided at alpha = 0.05.")),
             panel("Test result", uiOutput("test_story"), widget("test_plot"),
                   actions(actionButton("test_animate", "Explain the rejection regions", icon = decorative_icon("play"))),
                   DTOutput("test_table")))),
        nav_panel_hidden("simulation",
          section_head("Confidence interval laboratory", "Draw from the empirical population and watch each interval cover or miss the reference mean.", "Part 4"),
          split_panel(panel("Simulation controls",
            selectInput("sim_preset", "Experiment", c("Official 4.1 \u2014 25 \u00d7 15" = "4.1", "Official 4.2 \u2014 25 \u00d7 100" = "4.2",
                        "Official 4.3 \u2014 20 \u00d7 10" = "4.3", "Custom simulation" = "custom"), selectize = FALSE),
            conditionalPanel("input.sim_preset === 'custom'",
              selectInput("sim_variable", "Numerical variable", numeric_choices, "age", selectize = FALSE),
              selectInput("sim_size_preset", "Sample-size preset", c("10", "15", "30", "50", "100", "200"), "15", selectize = FALSE),
              numericInput("sim_size", "Sample size", 15, min = 2, max = 1000, step = 1),
              numericInput("sim_reps", "Repetitions", 25, min = 1, max = 300, step = 1),
              selectInput("sim_conf", "Confidence level", c("90%" = .90, "95%" = .95, "99%" = .99), .95, selectize = FALSE),
              numericInput("sim_seed", "Random seed", 30701, min = 0, max = .Machine$integer.max, step = 1)),
            sliderInput("sim_speed", "Seconds per sample", min = .25, max = 2.5, value = .8, step = .05),
            actions(actionButton("sim_run", "Run simulation", class = "btn-primary"),
                    actionButton("sim_reset", "Reset simulation")),
            checkboxInput("sim_compare", "Show official experiment comparison", FALSE),
            actions(downloadButton("sim_csv", "Download results"), downloadButton("sim_graph", "Download graph"))),
            div(class = "sim-area",
              panel("Interval playback",
                uiOutput("sim_metrics"), widget("sim_plot", "355px"),
                actions(actionButton("sim_play", "Play", icon = decorative_icon("play"), class = "btn-primary"),
                        actionButton("sim_pause", "Pause", icon = decorative_icon("pause")),
                        actionButton("sim_previous", "Previous sample"), actionButton("sim_next", "Next sample"))),
              conditionalPanel("input.sim_compare", panel("Compare the three official experiments",
                DTOutput("sim_compare_table"), actions(actionButton("sim_width_demo", "Replay sample-size comparison")),
                widget("sim_width"), widget("sim_coverage"))),
              navset_card_tab(
                nav_panel("Current sample", uiOutput("sample_line"), DTOutput("sample_values")),
                nav_panel("Empirical population", widget("sim_population")),
                nav_panel("Sample means", widget("sim_mean_plot")),
                nav_panel("Running coverage", widget("sim_running")))))),
        nav_panel_hidden("conclusions",
          section_head("Results and conclusions", "Compare the main findings across exploration, inference and simulation."),
          div(class = "pair", panel("Associations",
            p(exploratory[["1.9"]]$result), p(questions[["2.1.1"]]$result), p(questions[["2.1.3"]]$result)),
            panel("Hypothesis test decisions", lapply(tests, function(x) p(x$result)))),
          panel("Official Age simulation", DTOutput("final_coverage"),
                p("Larger draws produced narrower intervals in this experiment. Observed coverage varied across the three sets of draws.")),
          panel("Interpretation and limits", tags$ul(lapply(limitations, tags$li)),
                p("The charts summarize observed group differences and can guide more focused studies with verified patient histories."))),
        nav_panel_hidden("files",
          section_head("Project deliverables", "Download the completed project outputs."),
          panel("Files", uiOutput("deliverables"))))))))


server <- function(input, output, session) {
  go <- function(id) nav_select("active", id, session = session)
  for (id in names(nav_labels)) local({
    key <- id
    observeEvent(input[[paste0("nav_", key)]], go(key))
  })
  observeEvent(input$hero_sim, go("simulation"))
  observeEvent(input$hero_data, go("dataset"))
  observeEvent(input$active, session$sendCustomMessage("section-active", input$active), ignoreInit = TRUE)

  table_widget <- function(d, full = FALSE) {
    num <- which(vapply(d, is.numeric, logical(1)))
    result <- datatable(d, rownames = FALSE, escape = TRUE,
      options = list(scrollX = TRUE, pageLength = if (full) 12 else 10,
                     lengthChange = full, dom = if (full) "lfrtip" else "tip"),
      filter = if (full) "top" else "none", class = "stripe hover compact")
    if (length(num)) result <- formatSignif(result, num, digits = 5)
    result
  }
  interactive_plot <- function(p) {
    dark <- identical(input$theme_mode, "dark")
    if (dark) p <- p + theme(
      plot.background = element_rect(fill = "#1c212a", color = NA),
      panel.background = element_rect(fill = "#1c212a", color = NA),
      legend.background = element_rect(fill = "#1c212a", color = NA),
      text = element_text(color = "#ebeff6"), axis.text = element_text(color = "#c1cad6"),
      plot.subtitle = element_text(color = "#c1cad6"), panel.grid.major = element_line(color = "#363e4d"))
    p <- suppressWarnings(ggplotly(p, tooltip = "all"))
    plotly::config(p, displaylogo = FALSE, responsive = TRUE,
                   modeBarButtonsToRemove = c("lasso2d", "select2d"))
  }
  csv_download <- function(name, value) downloadHandler(name, function(file) write_csv_file(value(), file))
  write_csv_file <- function(value, file) readr::write_csv(value, file)
  png_download <- function(name, value) downloadHandler(name, function(file) {
    # Shiny supplies an extensionless temp file.
    ggplot2::ggsave(file, value(), device = ragg::agg_png, width = 8.4, height = 4.65,
                    dpi = 320, bg = "white")
  })
  note <- function(x) tagList(h3(x$title), takeaway(x$result), p(x$method), p(class = "caption", x$rationale),
                              if (!is.null(x$limitation)) p(class = "caption", x$limitation))
  output$data_table <- renderDT(table_widget(data, TRUE))
  output$dictionary <- renderDT(table_widget(dictionary))
  output$missing_table <- renderDT(table_widget(prepared$missing))
  output$audit_table <- renderDT(table_widget(prepared$audit))
  output$describe_table <- renderDT(table_widget(describe_all(data)))
  output$final_coverage <- renderDT(table_widget(official_comparison))
  output$sim_compare_table <- renderDT(table_widget(official_comparison))
  for (id in names(download_files)) local({
    name <- id
    path <- file.path(root, download_files[[name]])
    output[[name]] <- downloadHandler(basename(path), function(file) {
      if (!file.exists(path)) stop("Build this deliverable with run_all.R.")
      stopifnot(file.copy(path, file, overwrite = TRUE))
    })
  })
  output$dataset_cleaned <- downloadHandler("cleaned_data.csv", function(file) {
    stopifnot(file.copy(file.path(root, download_files[["cleaned"]]), file, overwrite = TRUE))
  })
  output$deliverables <- renderUI(div(class = "file-grid", lapply(names(download_files), function(id) {
    file <- file.path(root, download_files[[id]])
    if (file.exists(file)) div(class = "download-tile", strong(download_labels[[id]]),
                                tags$small(basename(file)), downloadButton(id, "Download"))
  })))
  # Active analyses are re-evaluated for the selected official subgroup.
  eda_result <- reactive({
    req(input$eda_id, input$eda_group)
    if (input$eda_group == "All") exploratory[[input$eda_id]]
    else explore(data[data$disease == input$eda_group, ])[[input$eda_id]]
  })
  output$eda_note <- renderUI(note(eda_result()))
  output$eda_plot <- renderPlotly(interactive_plot(eda_result()$plot))
  output$eda_table <- renderDT(table_widget(eda_result()$table), server = FALSE)
  output$eda_download <- png_download("exploratory-analysis.png", function() eda_result()$plot)
  query <- reactive(questions[[req(input$question_id)]])
  output$question_note <- renderUI(note(query()))
  output$question_plot <- renderPlotly(interactive_plot(query()$plot))
  output$question_table <- renderDT(table_widget(query()$table), server = FALSE)

  default_graph <- function() list(data = data, type = "Histogram", x = "total_bilirubin", y = "alt",
                                 group = "disease", bins = 25, trend = FALSE, indicator = "None")
  selection <- reactiveVal(default_graph())
  generated <- reactive({
    tryCatch(do.call(graph_selection, selection()), error = function(e) conditionMessage(e))
  })
  graph_frame <- reactiveVal(10L)
  graph_playing <- reactiveVal(FALSE)
  graph_reveal <- reactiveVal(FALSE)
  observeEvent(input$generate, {
    graph_playing(FALSE)
    graph_reveal(FALSE)
    selection(list(data = filter_records(data, input$gen_gender, input$gen_disease, input$gen_age),
      type = input$gen_type, x = input$gen_x, y = input$gen_y, group = input$gen_group,
      bins = input$gen_bins, trend = input$gen_trend, indicator = input$gen_indicator))
  })
  observeEvent(input$gen_reset, {
    a <- default_graph()
    for (key in c("type", "x", "y", "group", "indicator"))
      updateSelectInput(session, paste0("gen_", key), selected = a[[key]])
    updateSelectInput(session, "gen_gender", selected = "All")
    updateSelectInput(session, "gen_disease", selected = "All")
    updateSliderInput(session, "gen_age", value = age_range)
    updateSliderInput(session, "gen_bins", value = a$bins)
    updateCheckboxInput(session, "gen_trend", value = FALSE)
    graph_playing(FALSE)
    graph_reveal(FALSE)
    selection(a)
  })
  observeEvent(input$gen_animate, {
    a <- selection()
    if (is.character(generated())) return(showNotification(generated(), type = "warning"))
    if (!a$type %in% c("Histogram", "Scatter plot", "Mean comparison", "Correlation heatmap"))
      return(showNotification("Animation is available for histograms, scatter plots, mean comparisons and correlation matrices."))
    if (nrow(a$data) < 10) return(showNotification("Animation needs at least ten filtered records."))
    graph_reveal(TRUE)
    graph_frame(1L)
    graph_playing(TRUE)
  })
  observeEvent(input$gen_pause, graph_playing(FALSE))
  observe({
    if (graph_playing() && identical(input$active, "generator")) {
      invalidateLater(470, session)
      isolate({
        if (graph_frame() >= 10L) graph_playing(FALSE)
        else graph_frame(graph_frame() + 1L)
      })
    }
  })
  visible_graph <- reactive({
    result <- generated()
    if (is.character(result) || !graph_reveal()) return(result)
    a <- selection()
    # Fixed shuffling avoids treating original row order as chronological.
    row_order <- withr::with_seed(307, sample.int(nrow(a$data)))
    count <- max(5L, ceiling(nrow(a$data) * graph_frame() / 10))
    a$limits <- list()
    if (a$type %in% c("Histogram", "Scatter plot")) a$limits$x <- range(a$data[[a$x]], na.rm = TRUE)
    if (a$type == "Scatter plot") a$limits$y <- range(a$data[[a$y]], na.rm = TRUE)
    a$data <- a$data[head(row_order, count), , drop = FALSE]
    tryCatch(do.call(graph_selection, a), error = function(e) result)
  })
  output$gen_status <- renderUI({
    g <- visible_graph()
    if (is.character(g)) div(class = "notice", role = "status", g)
    else takeaway(paste(g$n, "records", if (graph_reveal()) "shown in the demonstration"),
                  if (graph_reveal()) "Shuffled data reveal. Frame order does not represent time.")
  })
  output$gen_plot <- renderPlotly({
    g <- visible_graph()
    validate(need(!is.character(g), "Generate a compatible graph to see results."))
    interactive_plot(g$chart)
  })
  output$gen_table <- renderDT({
    g <- visible_graph()
    validate(need(!is.character(g), ""))
    table_widget(g$table)
  }, server = FALSE)
  complete_graph <- function() {
    g <- generated()
    if (is.character(g)) stop(g)
    g
  }
  output$gen_download <- png_download("generated-graph.png", function() complete_graph()$chart)
  output$gen_csv <- csv_download("graph-summary.csv", function() complete_graph()$table)

  custom_test <- reactiveVal(NULL)
  test_stage <- reactiveVal(3L)
  test_playing <- reactiveVal(FALSE)
  observeEvent(input$test_run, {
    custom_test(tryCatch(welch_test(data, input$test_var, input$test_group, as.numeric(input$test_alpha), input$test_alt),
                         error = function(e) conditionMessage(e)))
    test_stage(3L)
    test_playing(FALSE)
  })
  observeEvent(input$test_mode, {
    test_stage(3L)
    test_playing(FALSE)
  })
  test_current <- reactive({
    mode <- req(input$test_mode)
    if (mode == "custom") custom_test() else tests[[mode]]
  })
  observeEvent(input$test_animate, {
    if (is.list(test_current())) {
      test_stage(1L)
      test_playing(TRUE)
    }
  })
  observe({
    if (test_playing() && identical(input$active, "tests")) {
      invalidateLater(720, session)
      isolate({
        if (test_stage() == 3L) test_playing(FALSE)
        else test_stage(test_stage() + 1L)
      })
    }
  })
  output$test_story <- renderUI({
    t <- test_current()
    if (is.null(t)) return(p("Set the controls and run an experimental test."))
    if (is.character(t)) return(div(class = "notice", role = "status", t))
    tagList(takeaway(t$result), tags$dl(class = "test-definitions",
      tags$dt("Contrast"), tags$dd(t$table$Contrast), tags$dt("Hypotheses"), tags$dd(t$H0, tags$br(), t$H1),
      tags$dt("Critical values"), tags$dd(paste(fmt(t$critical[is.finite(t$critical)], 3), collapse = ", ")),
      tags$dt("Interpretation"), tags$dd(if (t$table$P_value < t$table$Alpha) "The data support the stated alternative under the Welch assumptions." else "The data provide insufficient evidence for the stated alternative.")))
  })
  output$test_plot <- renderPlotly({ t <- test_current(); req(is.list(t)); interactive_plot(null_plot(t, test_stage())) })
  output$test_table <- renderDT({
    t <- test_current()
    req(is.list(t))
    z <- data.frame(Measure = gsub("_", " ", names(t$table)), Value = unlist(t$table), row.names = NULL)
    table_widget(z)
  })

  # Playback changes only the prefix shown. Sampling is only triggered by Run, Reset or a preset.
  sim <- reactiveVal(simulations[["4.1"]])
  sim_variable <- reactiveVal("age")
  sim_index <- reactiveVal(1L)
  sim_playing <- reactiveVal(FALSE)
  width_step <- reactiveVal(3L)
  width_playing <- reactiveVal(FALSE)
  set_sim <- function(new, variable) {
    sim_playing(FALSE)
    sim(new)
    sim_variable(variable)
    sim_index(1L)
  }
  observeEvent(input$sim_preset, {
    if (input$sim_preset != "custom") set_sim(simulations[[input$sim_preset]], "age")
  })
  observeEvent(input$sim_size_preset, updateNumericInput(session, "sim_size", value = as.integer(input$sim_size_preset)))
  valid_integer <- function(x, lo, hi) length(x) == 1 && is.finite(x) && x == floor(x) && x >= lo && x <= hi
  observeEvent(input$sim_run, {
    name <- input$sim_preset
    if (name != "custom") set_sim(simulations[[name]], "age")
    else {
      if (!valid_integer(input$sim_size, 2, 1000) || !valid_integer(input$sim_reps, 1, 300) ||
          !valid_integer(input$sim_seed, 0, .Machine$integer.max)) {
        return(showNotification("Enter whole numbers within the limits for size, repetitions and seed.", type = "error"))
      }
      v <- input$sim_variable
      result <- simulate_intervals(data[[v]], input$sim_size, input$sim_reps, as.numeric(input$sim_conf), input$sim_seed)
      set_sim(result, v)
    }
  })
  observeEvent(input$sim_reset, {
    updateSelectInput(session, "sim_preset", selected = "4.1")
    updateSelectInput(session, "sim_variable", selected = "age")
    updateSelectInput(session, "sim_size_preset", selected = "15")
    updateNumericInput(session, "sim_size", value = 15)
    updateNumericInput(session, "sim_reps", value = 25)
    updateNumericInput(session, "sim_seed", value = 30701)
    updateSelectInput(session, "sim_conf", selected = .95)
    updateSliderInput(session, "sim_speed", value = .8)
    updateCheckboxInput(session, "sim_compare", value = FALSE)
    width_playing(FALSE)
    width_step(3L)
    set_sim(simulations[["4.1"]], "age")
  })
  observeEvent(input$sim_play, {
    if (sim_index() >= nrow(sim()$table)) sim_index(1L)
    sim_playing(TRUE)
  })
  observeEvent(input$sim_pause, sim_playing(FALSE))
  observeEvent(input$sim_previous, { sim_playing(FALSE); sim_index(max(1L, sim_index() - 1L)) })
  observeEvent(input$sim_next, { sim_playing(FALSE); sim_index(min(nrow(sim()$table), sim_index() + 1L)) })
  observe({
    if (sim_playing() && identical(input$active, "simulation")) {
      invalidateLater(1000 * input$sim_speed, session)
      isolate({
        if (sim_index() >= nrow(sim()$table)) sim_playing(FALSE)
        else sim_index(sim_index() + 1L)
      })
    }
  })
  prefix <- reactive(head(sim()$table, sim_index()))
  output$sim_metrics <- renderUI({
    t <- prefix()
    div(class = "metrics mini", role = "status", "aria-live" = "polite",
        metric("Sample", paste0(sim_index(), "/", nrow(sim()$table)), paste("n =", t$Size[1])),
        metric("Running coverage", pct(mean(t$Contains)), paste(sum(t$Contains), "covered")),
        metric("Mean interval width", fmt(mean(t$Width), 2), variable_label(sim_variable(), FALSE)),
        metric("Confidence level", pct(sim()$confidence, 0), paste("Seed", sim()$seed)))
  })
  output$sim_plot <- renderPlotly({
    experiment <- sim()
    t <- prefix()
    dark <- identical(input$theme_mode, "dark")
    paper <- if (dark) "#1c212a" else "#FFFFFF"
    text_color <- if (dark) "#ebeff6" else "#142C42"
    grid_color <- if (dark) "#363e4d" else "#DCE8EE"
    chart <- plot_ly()
    for (status in names(covered_colors)) {
      rows <- t[t$Contains == (status == "Contains mean"), , drop = FALSE]
      if (!nrow(rows)) next
      color <- unname(covered_colors[status])
      line_x <- as.vector(rbind(rows$Lower, rows$Upper, NA_real_))
      line_y <- as.vector(rbind(rows$Sample, rows$Sample, NA_real_))
      marker_text <- sprintf("Sample %d<br>Mean: %s<br>CI: [%s, %s]<br>Width: %s",
                             rows$Sample, fmt(rows$Mean), fmt(rows$Lower), fmt(rows$Upper), fmt(rows$Width))
      chart <- chart |>
        add_trace(x = line_x, y = line_y, type = "scatter", mode = "lines",
                  name = status, legendgroup = status, hoverinfo = "skip",
                  line = list(color = color, width = 4)) |>
        add_markers(x = rows$Mean, y = rows$Sample, text = marker_text,
                    hoverinfo = "text", name = status, showlegend = FALSE,
                    legendgroup = status, marker = list(color = color, size = 7))
    }
    limits <- range(c(experiment$table$Lower, experiment$table$Upper, experiment$target))
    chart <- plotly::layout(chart,
      title = list(text = paste0(pct(experiment$confidence, 0), " confidence intervals for mean ",
                                 tolower(variable_label(sim_variable(), FALSE))), x = 0.03, font = list(size = 17)),
      xaxis = list(title = variable_label(sim_variable()), range = limits, gridcolor = grid_color),
      yaxis = list(title = "Sample number", range = c(.5, nrow(experiment$table) + .5), gridcolor = grid_color),
      shapes = list(list(type = "line", xref = "x", yref = "paper", x0 = experiment$target,
                         x1 = experiment$target, y0 = 0, y1 = 1,
                         line = list(color = text_color, width = 1.5, dash = "dash"))),
      paper_bgcolor = paper, plot_bgcolor = paper, font = list(color = text_color),
      legend = list(orientation = "h", x = 0, y = -0.22), margin = list(l = 55, r = 20, b = 90, t = 52))
    plotly::config(chart, displaylogo = FALSE, responsive = TRUE)
  })
  output$sim_population <- renderPlotly({
    f <- setNames(data.frame(sim()$pool), sim_variable())
    interactive_plot(hist_chart(f, sim_variable(), 25, "Empirical population"))
  })
  output$sample_line <- renderUI({
    x <- tail(prefix(), 1)
    takeaway(sprintf("Sample %d: mean %s, CI [%s, %s]", x$Sample, fmt(x$Mean, 3), fmt(x$Lower, 3), fmt(x$Upper, 3)),
             paste(if (x$Contains) "Contains" else "Misses", "the empirical population mean of", fmt(sim()$target, 3)))
  })
  output$sample_values <- renderDT(table_widget(data.frame(Observation = seq_len(nrow(sim()$draws)),
                                                Value = sim()$draws[, sim_index()])))
  output$sim_mean_plot <- renderPlotly({
    d <- data.frame(Mean = prefix()$Mean)
    interactive_plot(ggplot(d, aes(Mean)) + geom_histogram(bins = 20, fill = accent, color = "white") +
      geom_vline(xintercept = sim()$target, linetype = 2, color = "#9B3E2C") + chart_theme() +
      labs(title = "Sampling distribution of the means shown", x = variable_label(sim_variable()), y = "Draws"))
  })
  output$sim_running <- renderPlotly({
    d <- transform(prefix(), Observed = cumsum(Contains) / Sample)
    interactive_plot(ggplot(d, aes(Sample, Observed)) + geom_line(color = accent, linewidth = 1) +
      geom_point(color = accent) + geom_hline(yintercept = sim()$confidence, color = "#9B3E2C", linetype = 2) +
      scale_y_continuous(limits = c(0, 1), labels = pct) + chart_theme() +
      labs(title = "Running coverage compared with nominal level", y = "Coverage"))
  })
  observeEvent(input$sim_width_demo, { width_step(1L); width_playing(TRUE) })
  observe({
    if (width_playing() && isTRUE(input$sim_compare) && identical(input$active, "simulation")) {
      invalidateLater(900, session)
      isolate({
        if (width_step() >= 3L) width_playing(FALSE)
        else width_step(width_step() + 1L)
      })
    }
  })
  output$sim_width <- renderPlotly({
    set <- simulations[c("4.3", "4.1", "4.2")[seq_len(width_step())]]
    interactive_plot(simulation_comparisons(set)$interval_width)
  })
  output$sim_coverage <- renderPlotly(interactive_plot(simulation_comparisons(simulations)$coverage))
  output$sim_csv <- csv_download("simulation-results.csv", function() transform(sim()$table,
    Variable = sim_variable(), Confidence = sim()$confidence, Seed = sim()$seed, Empirical_mean = sim()$target))
  output$sim_graph <- png_download("confidence-intervals.png", function() ci_plot(sim(), sim_index(), sim_variable()))
}
shinyApp(ui, server)
