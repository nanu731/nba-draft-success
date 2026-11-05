# Technical-panel sensitivity of exploratory slot residuals to eligible curves.
# Reuses frozen outcomes, original class draws and the existing one-SE set.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
main <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible,complete)
comparison <- read_csv("data/results/model-comparison.csv",show_col_types = FALSE)
original <- read_json("data/results/draft-results.json",simplifyVector = TRUE)
best <- comparison |> slice_min(cv_rmse,n = 1,with_ties = FALSE)
eligible <- comparison |> filter(cv_rmse <= best$cv_rmse+best$cv_se)
formulas <- list(mean = war ~ 1,linear = war ~ pick,log = war ~ log(pick),
                 quadratic = war ~ poly(pick,2,raw = TRUE),cubic = war ~ poly(pick,3,raw = TRUE),
                 spline3 = war ~ splines::ns(pick,df = 3),spline4 = war ~ splines::ns(pick,df = 4))
classes <- sort(unique(main$draft_year))
repetitions <- original$meta$bootstrap_repetitions
set.seed(original$meta$bootstrap_seed)
draws <- replicate(repetitions,sample(classes,length(classes),replace = TRUE),simplify = FALSE)
weights <- t(vapply(draws,function(ids) tabulate(match(ids,classes),nbins = length(classes)),integer(length(classes))))
values <- matrix(NA_real_,length(classes),60)
values[cbind(match(main$draft_year,classes),main$pick)] <- main$war
available <- is.finite(values)
values[!available] <- 0
boot_means <- (weights %*% values)/(weights %*% available)
means <- colSums(values)/colSums(available)
class_indices <- split(seq_len(nrow(main)),main$draft_year)
grid <- tibble(pick = 1:60)
by_model <- map_dfr(eligible$model,function(model) {
  message("Checking eligible anomaly curve ",model)
  fit <- lm(formulas[[model]],data = main)
  prediction <- as.numeric(predict(fit,grid))
  residual <- means-prediction
  boot_predictions <- t(vapply(draws,function(ids) {
    rows <- unlist(class_indices[as.character(ids)],use.names = FALSE)
    as.numeric(predict(lm(formulas[[model]],data = main[rows, ]),grid))
  },numeric(60)))
  boot_residual <- boot_means-boot_predictions
  standard_error <- apply(boot_residual,2,sd,na.rm = TRUE)
  centered <- sweep(boot_residual,2,residual,"-")
  max_z <- apply(abs(sweep(centered,2,standard_error,"/")),1,max,na.rm = TRUE)
  critical <- quantile(max_z,.95,names = FALSE)
  low <- residual-critical*standard_error
  high <- residual+critical*standard_error
  tibble(model = model,pick = 1:60,mean_war = means,expected_war = prediction,residual = residual,
         simultaneous_low = low,simultaneous_high = high,scan_supported = low > 0 | high < 0)
})
summary <- by_model |> group_by(pick) |>
  summarise(n_eligible_models = n(),n_supporting_models = sum(scan_supported),
            residual_sign_stable = n_distinct(sign(residual)) == 1,
            supported_in_every_model = all(scan_supported),
            model_choice_dependent = n_distinct(sign(residual)) > 1 | (any(scan_supported) && !all(scan_supported)),
            .groups = "drop")
output <- list(schema_version = "nba-draft-anomaly-model-sensitivity-v1",status = "technical-review-candidate",
               meta = list(as_of = "2026-11-04",existing_selected_model = original$summary$selected_model,
                           one_se_cutoff = best$cv_rmse+best$cv_se,eligible_models = eligible$model,
                           class_resamples = repetitions,seed = original$meta$bootstrap_seed,
                           method = "Replay the original whole-class resamples for every curve within the original one-SE set. Compute a separate simultaneous 60-slot residual band within each fixed specification; no new pick model is selected.",
                           limitation = "Bands are conditional on each specification and are not jointly adjusted over models. Stable across these curves is a sensitivity screen, not proof of a durable or causal slot effect."),
               by_model = by_model,by_pick = summary,
               pick_56 = by_model |> filter(pick == 56),
               pick_56_interpretation = "The selected-log flag is conditional on that curve. Sign or support changes across eligible curves mean a model-choice-dependent sample exception, not an unconditional supported disadvantage.")
write_json(output,"data/results/anomaly-model-sensitivity.json",pretty = TRUE,auto_unbox = TRUE,na = "null",digits = 6)
write_csv(by_model,"data/results/anomaly-model-sensitivity.csv")
print(output$pick_56)
