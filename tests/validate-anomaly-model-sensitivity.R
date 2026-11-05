suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
output <- fromJSON("data/results/anomaly-model-sensitivity.json")
data <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible,complete)
stopifnot(nrow(output$by_model) == 360,nrow(output$by_pick) == 60)
for (model in c("log","linear","cubic")) {
  formula <- switch(model,log = war ~ log(pick),linear = war ~ pick,cubic = war ~ poly(pick,3,raw = TRUE))
  residual <- mean(data$war[data$pick == 56])-as.numeric(predict(lm(formula,data = data),data.frame(pick = 56)))
  row <- output$pick_56 |> filter(.data$model == .env$model)
  stopifnot(abs(row$residual-residual) < 1e-6)
}
# These independent technical-panel replays are acceptance checks, not a fit target.
stopifnot(abs(output$pick_56$residual[output$pick_56$model == "log"]-(-.675138)) < 1e-5,
          abs(output$pick_56$residual[output$pick_56$model == "linear"]-.4084) < 1e-3,
          abs(output$pick_56$residual[output$pick_56$model == "cubic"]-(-.4424)) < 1e-3,
          output$by_pick$model_choice_dependent[output$by_pick$pick == 56],
          !output$by_pick$supported_in_every_model[output$by_pick$pick == 56])
message("Verified all six eligible curve screens and independent #56 point checks; exception is model-choice-dependent.")
published <- read_json("data/results/draft-results.json",simplifyVector = TRUE)
row <- published$anomalies |> filter(pick == 56)
stopifnot(row$functional_form_choice_dependent,row$conditional_selected_model_candidate,!row$durable_candidate,
          published$summary$n_durable_anomaly_candidates == 0)
