# Run from the project root to exercise Shiny reactive behavior and input validation.
app <- source("app/app.R", encoding = "UTF-8")$value

shiny::testServer(app, {
  session$setInputs(active = "exploration", eda_id = "1.1", eda_group = "All")
  stopifnot(sum(eda_result()$table$n) == 583L)
  session$setInputs(eda_id = "1.7", eda_group = "No Liver Disease")
  stopifnot(nrow(eda_result()$table) == 1, eda_result()$table$n == sum(is.finite(data$ag_ratio[data$disease == "No Liver Disease"])))
  for (id in names(questions)) {
    session$setInputs(question_id = id)
    stopifnot(query()$id == id)
  }

  session$setInputs(active = "generator", gen_gender = "All", gen_disease = "All", gen_age = age_range,
                    gen_group = "disease", gen_bins = 20, gen_trend = TRUE, gen_indicator = "Median")
  x <- c("age", "gender", "disease", "gender", "alt", "age", "age", "gender")
  y <- c("alt", "albumin", "albumin", "albumin", "ast", "alt", "alt", "albumin")
  for (i in seq_along(graph_types)) {
    session$setInputs(gen_type = graph_types[i], gen_x = x[i], gen_y = y[i], generate = i)
    g <- generated()
    stopifnot(is.list(g), g$n == 583L, nrow(g$table) > 0,
              length(suppressWarnings(ggplot_build(g$chart)$data)) > 0)
  }
  session$setInputs(gen_animate = 1L)
  stopifnot(graph_reveal(), graph_playing(), is.list(visible_graph()))
  session$setInputs(gen_pause = 1L)
  stopifnot(!graph_playing())
  session$setInputs(gen_type = "Scatter plot", gen_x = "gender", generate = 20)
  stopifnot(grepl("numerical X", generated()))
  session$setInputs(gen_type = "Histogram", gen_x = "age", gen_gender = "Female",
                    gen_disease = "Liver Disease", gen_age = c(4, 4), generate = 21)
  stopifnot(grepl("no complete observations", generated()))
  session$setInputs(gen_reset = 1L)
  stopifnot(generated()$n == 583L, !graph_reveal())

  session$setInputs(active = "tests", test_mode = "3.1")
  stopifnot(test_current()$table$Decision == "Reject H0")
  session$setInputs(test_mode = "3.2")
  stopifnot(test_current()$table$Difference < 0)
  session$setInputs(test_mode = "custom", test_var = "age", test_group = "gender",
                    test_alpha = "0.1", test_alt = "greater", test_run = 1L)
  stopifnot(test_current()$alternative == "greater", test_current()$table$Alpha == .1,
            test_current()$table$Group_A == "Female")
  session$setInputs(test_animate = 1L)
  stopifnot(test_stage() >= 1, test_stage() <= 3)

  session$setInputs(active = "simulation", sim_preset = "4.1", sim_speed = .25)
  stopifnot(dim(sim()$draws)[1] == 15L, sim_index() == 1L)
  session$setInputs(sim_next = 1L)
  stopifnot(sim_index() == 2L)
  session$setInputs(sim_previous = 1L)
  stopifnot(sim_index() == 1L)
  initial <- sim()$draws
  session$setInputs(sim_play = 1L)
  session$elapse(800)
  stopifnot(sim_index() > 1L, identical(initial, sim()$draws))
  session$setInputs(sim_pause = 1L, sim_speed = 1)
  paused <- sim_index()
  session$elapse(1500)
  stopifnot(sim_index() == paused, identical(initial, sim()$draws))
  for (id in c("4.2", "4.3")) {
    session$setInputs(sim_preset = id)
    stopifnot(identical(sim()$draws, simulations[[id]]$draws), sim_index() == 1L)
  }
  session$setInputs(sim_preset = "custom", sim_variable = "ag_ratio", sim_size_preset = "30", sim_size = 12,
                    sim_reps = 7, sim_conf = "0.9", sim_seed = 42, sim_run = 1L)
  stopifnot(length(sim()$pool) == 579L, identical(dim(sim()$draws), c(12L, 7L)),
            sim()$confidence == .9, sim_variable() == "ag_ratio")
  session$setInputs(sim_size = 1, sim_run = 2L)
  stopifnot(identical(dim(sim()$draws), c(12L, 7L)))
  session$setInputs(sim_reset = 1L)
  stopifnot(identical(sim()$draws, simulations[["4.1"]]$draws), sim_index() == 1L)
})
cat("Dashboard reactive checks passed.\n")

