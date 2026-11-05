# A real historical illustration of a SLOT'S fitted expected four-season outcome.
# Fixed protocol: expected-pick-protocol.md. Existing three test classes are reused.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
EXPECTED_WAR_CALIPER <- .10
EXPECTED_WAR_RMSE_MARGIN <- .05
EXPECTED_TIE <- 1e-12
EXPECTED_MINUTE_TIE <- 1e-8

expected_reference_library <- function() {
  windows <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible)
  library <- windows |> filter(complete,is.finite(war)) |>
    mutate(profile_id = paste0(bref_id,":",draft_year,":4"),
           first_season = sprintf("%d-%02d",draft_year,(draft_year+1)%%100),
           last_season = sprintf("%d-%02d",draft_year+3,(draft_year+4)%%100)) |> arrange(draft_year,pick)
  stopifnot(nrow(library) == 828,all(is.finite(library$minutes)),sum(library$minutes == 0) == 93)
  list(all = windows,complete = library)
}

expected_rank <- function(pool,war_target,minutes_target = NULL,k = 3) {
  remaining <- seq_len(nrow(pool)); result <- integer()
  war_gap <- abs(pool$war-war_target)
  minute_gap <- if (is.null(minutes_target)) NULL else abs(pool$minutes-minutes_target)
  while (length(remaining) && length(result)<k) {
    if (!is.null(minute_gap)) {
      tied <- remaining[minute_gap[remaining] <= min(minute_gap[remaining])+EXPECTED_MINUTE_TIE]
      tied <- tied[war_gap[tied] <= min(war_gap[tied])+EXPECTED_TIE]
    } else tied <- remaining[war_gap[remaining] <= min(war_gap[remaining])+EXPECTED_TIE]
    tied <- tied[order(pool$draft_year[tied],pool$profile_id[tied])]
    result <- c(result,tied)
    remaining <- setdiff(remaining,tied)
  }
  head(result,k)
}

expected_joint_hull <- function(pool) {
  x <- as.matrix(pool[c("war","minutes")])
  center <- colMeans(x); scale <- apply(x,2,sd)
  standardized <- sweep(sweep(x,2,center,"-"),2,scale,"/")
  list(center = center,scale = scale,polygon = standardized[chull(standardized), ,drop = FALSE])
}
expected_inside_hull <- function(war,minutes,hull) {
  x <- cbind(war,minutes)
  x <- sweep(sweep(x,2,hull$center,"-"),2,hull$scale,"/")
  polygon <- hull$polygon
  crosses <- vapply(seq_len(nrow(polygon)),function(i) {
    a <- polygon[i, ]; b <- polygon[if (i == nrow(polygon)) 1 else i+1, ]
    (b[1]-a[1])*(x[,2]-a[2])-(b[2]-a[2])*(x[,1]-a[1])
  },numeric(nrow(x)))
  if (nrow(x) == 1) crosses <- matrix(crosses,nrow = 1)
  apply(crosses,1,function(z) all(z >= -1e-10) || all(z <= 1e-10))
}

expected_calibration <- function(pool) {
  stopifnot(nrow(pool)>=3)
  war_gaps <- minute_gaps <- numeric(nrow(pool))
  for (i in seq_len(nrow(pool))) {
    other <- pool[-i, ]
    closest <- min(abs(other$war-pool$war[i]))
    war_gaps[i] <- closest
    within <- other[abs(other$war-pool$war[i]) <= closest+EXPECTED_WAR_CALIPER+EXPECTED_TIE, ]
    selected <- expected_rank(within,pool$war[i],pool$minutes[i],1)
    minute_gaps[i] <- abs(within$minutes[selected]-pool$minutes[i])
  }
  list(war_gap_ceiling = max(.25,as.numeric(quantile(war_gaps,.95))),
       minutes_gap_ceiling = as.numeric(quantile(minute_gaps,.95)),
       hull = expected_joint_hull(pool),n = nrow(pool))
}

# One predicate governs whether WAR itself can support an emitted reference.
# A tiny distance beyond the observed range does not make extrapolation supported.
expected_war_support <- function(war_target,pool,calibration,reference_war = NULL) {
  if (!nrow(pool)) return(list(supported = FALSE,reason = "empty_reference_pool",in_range = FALSE,
                               nearest_gap = NA_real_,reference_gap = NA_real_))
  in_range <- war_target >= min(pool$war) && war_target <= max(pool$war)
  nearest_gap <- min(abs(pool$war-war_target))
  reference_gap <- if (is.null(reference_war)) nearest_gap else abs(reference_war-war_target)
  reason <- if (!in_range) "war_target_outside_library_range" else if (nearest_gap > calibration$war_gap_ceiling) {
    "nearest_war_gap_above_support"
  } else if (reference_gap > calibration$war_gap_ceiling) "reference_war_gap_above_support" else "inside_war_support"
  list(supported = in_range && nearest_gap <= calibration$war_gap_ceiling && reference_gap <= calibration$war_gap_ceiling,
       reason = reason,in_range = in_range,nearest_gap = nearest_gap,reference_gap = reference_gap)
}

expected_proposal <- function(war_target,minutes_target,pool,calibration) {
  if (!nrow(pool)) return(list(status = "unavailable",reason = "empty_reference_pool",baseline_id = NULL,
                               proposed_id = NULL,emitted_id = NULL,inside_hull = FALSE,n_inside_war_caliper = 0))
  baseline <- expected_rank(pool,war_target,k = 1)
  baseline_gap <- abs(pool$war[baseline]-war_target)
  within <- which(abs(pool$war-war_target) <= baseline_gap+EXPECTED_WAR_CALIPER+EXPECTED_TIE)
  baseline_support <- expected_war_support(war_target,pool,calibration)
  if (!baseline_support$supported) return(list(status = "no_supported_reference",reason = baseline_support$reason,
    baseline_id = pool$profile_id[baseline],proposed_id = NULL,emitted_id = NULL,
    inside_hull = expected_inside_hull(war_target,minutes_target,calibration$hull),
    n_inside_war_caliper = length(within),baseline_gap = baseline_gap,proposed_war_gap = NA_real_,proposed_minutes_gap = NA_real_))
  proposed <- within[expected_rank(pool[within, ],war_target,minutes_target,1)]
  feasible <- expected_inside_hull(war_target,minutes_target,calibration$hull)
  war_supported <- expected_war_support(war_target,pool,calibration,pool$war[proposed])$supported
  minutes_supported <- abs(pool$minutes[proposed]-minutes_target) <= calibration$minutes_gap_ceiling
  supported <- feasible && war_supported && minutes_supported
  reason <- if (!feasible) "joint_target_outside_observed_hull" else if (!war_supported) "war_gap_outside_reference_support" else if (!minutes_supported) "actual_reference_minutes_gap_outside_support" else "within_locked_joint_support"
  list(status = if (supported) "supported_joint_proposal" else "war_only_fallback",reason = reason,
       baseline_id = pool$profile_id[baseline],proposed_id = pool$profile_id[proposed],
       emitted_id = pool$profile_id[if (supported) proposed else baseline],inside_hull = feasible,
       n_inside_war_caliper = length(within),baseline_gap = baseline_gap,
       proposed_war_gap = pool$war[proposed]-war_target,proposed_minutes_gap = pool$minutes[proposed]-minutes_target)
}

expected_two_response_fit <- function(pool) lm(cbind(war,minutes) ~ log(pick),data = pool)
expected_predictions <- function(fit) {
  predicted <- predict(fit,newdata = tibble(pick = 1:60))
  tibble(pick = 1:60,war = predicted[,"war"],minutes = predicted[,"minutes"])
}

evaluate_expected_policy <- function(library) {
  development <- library |> filter(draft_year <= 2019)
  held_out <- library |> filter(draft_year >= 2020)
  stopifnot(nrow(development) == 650,nrow(held_out) == 178)
  fit <- expected_two_response_fit(development)
  predictions <- expected_predictions(fit)
  calibration <- expected_calibration(development)
  cases <- map_dfr(seq_len(nrow(held_out)),function(i) {
    observed <- held_out[i, ]; target <- predictions[predictions$pick == observed$pick, ]
    proposal <- expected_proposal(target$war,target$minutes,development,calibration)
    baseline <- development[match(proposal$baseline_id,development$profile_id), ]
    baseline_supported <- expected_war_support(target$war,development,calibration)$supported
    emitted <- if (is.null(proposal$emitted_id)) NULL else development[match(proposal$emitted_id,development$profile_id), ]
    baseline_id <- if (baseline_supported) baseline$profile_id else NA_character_
    baseline_war <- if (baseline_supported) baseline$war else NA_real_
    baseline_minutes <- if (baseline_supported) baseline$minutes else NA_real_
    emitted_id <- if (is.null(emitted)) NA_character_ else emitted$profile_id
    emitted_war <- if (is.null(emitted)) NA_real_ else emitted$war
    emitted_minutes <- if (is.null(emitted)) NA_real_ else emitted$minutes
    tibble(draft_year = observed$draft_year,pick = observed$pick,profile_id = observed$profile_id,
      observed_war = observed$war,observed_minutes = observed$minutes,
      fitted_war = target$war,fitted_minutes = target$minutes,
      baseline_id = baseline_id,baseline_war = baseline_war,baseline_minutes = baseline_minutes,
      proposed_id = if (is.null(proposal$proposed_id)) NA_character_ else proposal$proposed_id,emitted_id = emitted_id,
      emitted_war = emitted_war,emitted_minutes = emitted_minutes,
      proposal_status = proposal$status,proposal_reason = proposal$reason,
      baseline_war_sq_error = (baseline_war-observed$war)^2,
      emitted_war_sq_error = (emitted_war-observed$war)^2,
      baseline_minutes_sq_error = (baseline_minutes-observed$minutes)^2,
      emitted_minutes_sq_error = (emitted_minutes-observed$minutes)^2)
  })
  write_csv(cases,"data/private/.source-expected-pick-policy-cases.csv")
  by_class <- cases |> group_by(draft_year) |>
    summarise(n = n(),joint_supported = sum(proposal_status == "supported_joint_proposal"),
      baseline_war_rmse = sqrt(mean(baseline_war_sq_error)),emitted_war_rmse = sqrt(mean(emitted_war_sq_error)),
      baseline_minutes_rmse = sqrt(mean(baseline_minutes_sq_error)),emitted_minutes_rmse = sqrt(mean(emitted_minutes_sq_error)),
      minutes_mse_difference = mean(emitted_minutes_sq_error-baseline_minutes_sq_error),.groups = "drop")
  metrics <- list(n = nrow(cases),n_classes = n_distinct(cases$draft_year),library_n = nrow(development),
    baseline_supported_n = sum(!is.na(cases$baseline_id)),emitted_supported_n = sum(!is.na(cases$emitted_id)),
    baseline_war_rmse = sqrt(mean(cases$baseline_war_sq_error)),emitted_war_rmse = sqrt(mean(cases$emitted_war_sq_error)),
    fitted_war_rmse = sqrt(mean((cases$fitted_war-cases$observed_war)^2)),
    training_mean_war_rmse = sqrt(mean((mean(development$war)-cases$observed_war)^2)),
    baseline_minutes_rmse = sqrt(mean(cases$baseline_minutes_sq_error)),emitted_minutes_rmse = sqrt(mean(cases$emitted_minutes_sq_error)),
    fitted_minutes_rmse = sqrt(mean((cases$fitted_minutes-cases$observed_minutes)^2)),
    training_mean_minutes_rmse = sqrt(mean((mean(development$minutes)-cases$observed_minutes)^2)),
    joint_supported_n = sum(cases$proposal_status == "supported_joint_proposal"),
    fallback_n = sum(cases$proposal_status != "supported_joint_proposal"))
  slot_means <- cases |> group_by(pick) |> summarise(n = n(),observed_war = mean(observed_war),observed_minutes = mean(observed_minutes),
      baseline_war = first(baseline_war),baseline_minutes = first(baseline_minutes),
      emitted_war = first(emitted_war),emitted_minutes = first(emitted_minutes),.groups = "drop")
  subset <- cases |> filter(proposal_status == "supported_joint_proposal")
  supported_metrics <- list(n = nrow(subset),baseline_war_rmse = sqrt(mean(subset$baseline_war_sq_error)),
    emitted_war_rmse = sqrt(mean(subset$emitted_war_sq_error)),baseline_minutes_rmse = sqrt(mean(subset$baseline_minutes_sq_error)),
    emitted_minutes_rmse = sqrt(mean(subset$emitted_minutes_sq_error)),
    definition = "Same supported-joint target subset for both policies; not the primary all-178 score")
  list(metrics = metrics,by_class = by_class,supported_subset = supported_metrics,slot_means = slot_means,
       training_calibration = list(war_gap_ceiling = calibration$war_gap_ceiling,minutes_gap_ceiling = calibration$minutes_gap_ceiling),
       caution = "These are the same three already-used 2020-2022 test classes, not a new untouched test. Squared error assesses an expected mean on equal denominators; the named person is an illustration, not a forecast of a particular draftee. Three classes do not establish precise population noninferiority or superiority.")
}

expected_target_uncertainty <- function(library,repetitions = 2000,seed = 20261104) {
  x <- cbind(1,log(library$pick)); y <- as.matrix(library[c("war","minutes")])
  classes <- sort(unique(library$draft_year))
  grid <- cbind(1,log(1:60))
  war <- minutes <- matrix(NA_real_,repetitions,60)
  set.seed(seed)
  for (i in seq_len(repetitions)) {
    sampled <- sample(classes,length(classes),replace = TRUE)
    weights <- tabulate(match(sampled,classes),nbins = length(classes))[match(library$draft_year,classes)]
    coefficients <- solve(crossprod(x,x*weights),crossprod(x,y*weights))
    predicted <- grid %*% coefficients
    war[i, ] <- predicted[,1]; minutes[i, ] <- predicted[,2]
  }
  limits <- function(matrix) apply(matrix,2,quantile,c(.025,.975),names = FALSE)
  list(war = war,minutes = minutes,war_ci = limits(war),minutes_ci = limits(minutes),
       correlation = vapply(1:60,function(i) cor(war[,i],minutes[,i]),numeric(1)))
}

expected_person <- function(row,war_target,minutes_target,observed_slot_minutes) {
  list(profile_id = row$profile_id,bref_id = row$bref_id,player = row$player,draft_year = row$draft_year,pick = row$pick,
    first_season = row$first_season,last_season = row$last_season,war = row$war,minutes = row$minutes,games = row$games,
    lebron = row$lebron,rate_support = if (row$minutes == 0) "undefined_no_minutes" else if (row$minutes<100) "low_exposure" else "observed_context_only",
    war_gap = row$war-war_target,minutes_gap = row$minutes-minutes_target,
    minutes_minus_observed_slot_mean = row$minutes-observed_slot_minutes)
}

generate_expected_pick_references <- function() {
  populations <- expected_reference_library(); library <- populations$complete
  original <- read_json("data/results/draft-results.json",simplifyVector = TRUE)
  evaluation <- evaluate_expected_policy(library)
  fit <- expected_two_response_fit(library)
  predictions <- expected_predictions(fit)
  calibration <- expected_calibration(library)
  uncertainty <- expected_target_uncertainty(library,original$meta$bootstrap_repetitions,original$meta$bootstrap_seed)
  stopifnot(max(abs(predictions$war-original$picks$expected_war)) < 1e-6,
            max(abs(uncertainty$war_ci[1, ]-original$picks$expected_war_low)) < 1e-6,
            max(abs(uncertainty$war_ci[2, ]-original$picks$expected_war_high)) < 1e-6)
  hull_supported <- expected_inside_hull(original$picks$expected_war,predictions$minutes,calibration$hull)
  m <- evaluation$metrics
  gates <- list(war_rmse_within_locked_margin = isTRUE(m$emitted_war_rmse <= m$baseline_war_rmse+EXPECTED_WAR_RMSE_MARGIN),
    pooled_minutes_improved = isTRUE(m$emitted_minutes_rmse < m$baseline_minutes_rmse),
    two_of_three_classes_minutes_improved = isTRUE(sum(evaluation$by_class$minutes_mse_difference<0)>=2),
    fitted_minutes_beats_training_mean = isTRUE(m$fitted_minutes_rmse < m$training_mean_minutes_rmse),
    full_display_joint_targets_feasible = all(hull_supported))
  richer_passes <- all(unlist(gates))
  primary_method <- if (richer_passes) "war_caliper_then_expected_exposure" else "nearest_fitted_war"
  picks <- map(1:60,function(slot) {
    target <- original$picks[original$picks$pick == slot, ]
    minutes_target <- predictions$minutes[slot]
    observed_all <- populations$all |> filter(pick == .env$slot)
    observed_complete <- library |> filter(pick == .env$slot)
    observed_slot_minutes <- mean(observed_all$minutes)
    proposal <- expected_proposal(target$expected_war,minutes_target,library,calibration)
    baseline_order <- expected_rank(library,target$expected_war,k = 3)
    within <- library[abs(library$war-target$expected_war) <= proposal$baseline_gap+EXPECTED_WAR_CALIPER+EXPECTED_TIE, ]
    use_joint <- richer_passes && proposal$status == "supported_joint_proposal"
    selected_id <- if (use_joint) proposal$emitted_id else proposal$baseline_id
    baseline_support <- expected_war_support(target$expected_war,library,calibration)
    baseline_supported <- baseline_support$supported
    primary_supported <- if (use_joint) TRUE else baseline_supported
    choices <- if (use_joint) within[expected_rank(within,target$expected_war,minutes_target,3), ] else library[baseline_order, ]
    alternatives <- map(seq_len(nrow(choices)),function(i) {
      reference <- choices[i, ]
      person <- expected_person(reference,target$expected_war,minutes_target,observed_slot_minutes)
      person$rank <- i
      person$from_selected_slot <- reference$pick == slot
      candidate_war_support <- expected_war_support(target$expected_war,library,calibration,reference$war)
      person$within_war_support <- candidate_war_support$supported
      person$within_minutes_support <- abs(person$minutes_gap) <= calibration$minutes_gap_ceiling
      person$support_status <- if (!person$within_war_support) "unsupported_reference" else if (use_joint && !person$within_minutes_support) {
        "unsupported_joint_candidate"
      } else if (use_joint) "supported_joint_illustration" else "supported_WAR_only_illustration"
      person$reason_codes <- as.list(if (!person$within_war_support) candidate_war_support$reason else if (use_joint && !person$within_minutes_support) {
        "actual_minutes_gap_above_leave_one_out_ceiling"
      } else if (use_joint) "inside_locked_war_and_minutes_support" else "WAR_only_support_no_rate_or_workload_likeness_claim")
      person
    })
    low_id <- expected_rank(library,target$expected_war_low,k = 1)
    high_id <- expected_rank(library,target$expected_war_high,k = 1)
    paired_reference <- function(bound) {
      draw <- which.min(abs(uncertainty$war[,slot]-bound))
      pair_war <- uncertainty$war[draw,slot]; pair_minutes <- uncertainty$minutes[draw,slot]
      pair_proposal <- expected_proposal(pair_war,pair_minutes,library,calibration)
      pair_joint <- richer_passes && pair_proposal$status == "supported_joint_proposal"
      pair_war_supported <- expected_war_support(pair_war,library,calibration)$supported
      list(war = pair_war,minutes = pair_minutes,
           reference_id = if (!pair_war_supported) NULL else if (pair_joint) pair_proposal$emitted_id else pair_proposal$baseline_id,
           method = if (pair_joint) "war_caliper_then_expected_exposure" else "nearest_fitted_war",
           draw_index = draw)
    }
    paired_low <- paired_reference(target$expected_war_low); paired_high <- paired_reference(target$expected_war_high)
    list(pick = slot,horizon = 4,status = if (primary_supported) "supported_illustration" else "no_supported_reference",
      support_scope = if (use_joint) "unconditional four-season WAR and expected exposure under the locked support rules" else "unconditional four-season WAR only; minutes and rate are context, not likeness claims",
      primary_method = if (use_joint) primary_method else "nearest_fitted_war",
      selected_candidate_id = if (primary_supported) selected_id else NULL,
      target = list(expected_war = target$expected_war,war_low = target$expected_war_low,war_high = target$expected_war_high,
        expected_minutes = if (hull_supported[slot]) minutes_target else NA_real_,diagnostic_fitted_minutes = minutes_target,
        minutes_low = uncertainty$minutes_ci[1,slot],minutes_high = uncertainty$minutes_ci[2,slot],
        joint_target_feasible = hull_supported[slot],paired_target_draw_correlation = uncertainty$correlation[slot],
        rate_target = NULL,rate_definition = "No unconditional on-court rate is assigned; nonparticipants have no rate and candidate rates are contextual only"),
      observed_slot = list(n_selected = nrow(observed_all),n_complete_war = nrow(observed_complete),
        n_unresolved_war = sum(!observed_all$complete),n_nba = sum(observed_all$played),
        mean_war = mean(observed_complete$war),median_war = median(observed_complete$war),
        minimum_war = min(observed_complete$war),maximum_war = max(observed_complete$war),
        mean_minutes_all_selections = observed_slot_minutes,mean_minutes_complete_war = mean(observed_complete$minutes),
        minimum_minutes = min(observed_all$minutes),maximum_minutes = max(observed_all$minutes),
        fitted_target_outside_observed_war_range = target$expected_war < min(observed_complete$war) || target$expected_war > max(observed_complete$war),
        fitted_minutes_outside_observed_slot_range = minutes_target < min(observed_all$minutes) || minutes_target > max(observed_all$minutes)),
      joint_proposal = proposal,war_caliper_allowance = EXPECTED_WAR_CALIPER,n_inside_war_caliper = proposal$n_inside_war_caliper,
      war_gap_ceiling = calibration$war_gap_ceiling,minutes_gap_ceiling = calibration$minutes_gap_ceiling,
      baseline_reference = c(expected_person(library[baseline_order[1], ],target$expected_war,minutes_target,observed_slot_minutes),
                             list(war_support = baseline_support)),
      alternatives = alternatives,
      target_uncertainty = list(low_war_reference_id = library$profile_id[low_id],high_war_reference_id = library$profile_id[high_id],
        n_complete_profiles_inside_war_interval = sum(library$war >= target$expected_war_low & library$war <= target$expected_war_high),
        WAR_only_projection_name_changes = library$profile_id[low_id] != proposal$baseline_id || library$profile_id[high_id] != proposal$baseline_id,
        paired_draw_near_low_WAR_limit = paired_low,paired_draw_near_high_WAR_limit = paired_high,
        policy_name_changes_in_paired_examples = !identical(paired_low$reference_id,selected_id) || !identical(paired_high$reference_id,selected_id),
        interpretation = "Mean-target uncertainty conditional on the selected curve, not an individual outcome interval or a probability of becoming the named person. The two paired examples are actual class draws near marginal WAR quantiles, not a joint95% region or exhaustive name uncertainty. WAR-only endpoint projections are separate. Do not combine marginal interval corners."))
  })
  sha256 <- function(path) strsplit(system2("shasum",c("-a","256",shQuote(path)),stdout = TRUE)," ")[[1]][1]
  output <- list(schema_version = "nba-draft-expected-pick-reference-v1",method_version = "expected-pick-v1",
    technical_approval = list(status = "pending",required_approvals = 5,approved = 0,public_release = FALSE),
    meta = list(as_of = "2026-11-04",horizon = 4,n_eligible_selections = 838,n_complete_library = nrow(library),
      n_no_nba = sum(library$minutes == 0),n_unresolved_excluded = 10,primary_method = primary_method,
      definition = "A real historical illustration of a slot's FITTED expected four-season WAR, not its observed median, not an individual-player query, and not a predicted person or play style",
      expected_minutes_population = "Complete-WAR selections including confirmed nonparticipants, excluding ten unresolved WAR windows",
      gap_sign = "Actual reference minus fitted target; observed-slot minutes gap is separately labeled",
      war_model = "Existing validated log-pick specification; no reselection",minutes_model = "Same-row same-design unconditional minutes~log(pick)",
      numeric_war_tie_tolerance = EXPECTED_TIE,numeric_minutes_tie_tolerance = EXPECTED_MINUTE_TIE,
      war_caliper_allowance = EXPECTED_WAR_CALIPER,war_rmse_margin = EXPECTED_WAR_RMSE_MARGIN,
      support = "The complete library includes all resolved zero/low-exposure outcomes; 1000-minute filtering is not applied. Numeric close-WAR support is descriptive. Joint support additionally requires convex-hull feasibility and actual minutes gap within candidate-only leave-one-out95% calibration; otherwise WAR-only fallback.",
      uncertainty = "Original whole-class schedule and fixed log specifications; same joint response rows for WAR/minutes. Existing WAR intervals are reproduced. No provider-estimation or model-selection uncertainty is added.",
      input_hashes = list(windows = sha256("data/private/.source-player-windows.csv"),validated_results = sha256("data/results/draft-results.json"),
        locked_protocol = sha256("docs/methods/expected-pick-protocol.md"),implementation = sha256("scripts/expected-pick-references.R")),
      protocol = "docs/methods/expected-pick-protocol.md",individual_player_research = "Preserved separately and not the product anchor"),
    promotion_gates = gates,held_out_validation = evaluation,picks = picks)
  write_json(output,"data/results/expected-pick-references.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  write_json(list(primary_method = primary_method,gates = gates,evaluation = evaluation),"data/results/expected-pick-reference-diagnostics.json",pretty = TRUE,auto_unbox = TRUE,na = "null",null = "null",digits = 6)
  print(evaluation$metrics)
  print(gates)
  message("Expected-pick candidate built; primary method: ",primary_method,"; technical approval pending.")
}

if (sys.nframe() == 0L) generate_expected_pick_references()
