# Independent checks for the expected SLOT outcome, not selected-player twins.
suppressPackageStartupMessages({library(tidyverse); library(jsonlite)})
source("scripts/expected-pick-references.R")
output <- read_json("data/results/expected-pick-references.json",simplifyVector = FALSE)
original <- fromJSON("data/results/draft-results.json")
all <- read_csv("data/private/.source-player-windows.csv",show_col_types = FALSE) |> filter(horizon == 4,eligible)
library <- all[all$complete, ] |>
  mutate(profile_id = paste0(bref_id,":",draft_year,":4"),
         first_season = sprintf("%d-%02d",draft_year,(draft_year+1)%%100),
         last_season = sprintf("%d-%02d",draft_year+3,(draft_year+4)%%100)) |> arrange(draft_year,pick)
train <- library[library$draft_year <= 2019, ]; test <- library[library$draft_year >= 2020, ]
close <- function(a,b,tolerance = 4e-6) stopifnot(length(a) == length(b),all(abs(a-b) < tolerance))
stopifnot(nrow(library) == 828,nrow(train) == 650,nrow(test) == 178,sum(library$minutes == 0) == 93,
          all(is.na(library$lebron[library$minutes == 0])),length(output$picks) == 60,
          output$technical_approval$status == "pending",!output$technical_approval$public_release)
sha256 <- function(path) strsplit(system2("shasum",c("-a","256",shQuote(path)),stdout = TRUE)," ")[[1]][1]
stopifnot(output$meta$input_hashes$implementation == sha256("scripts/expected-pick-references.R"),
          output$meta$input_hashes$locked_protocol == sha256("docs/methods/expected-pick-protocol.md"))

rank_independently <- function(pool,war_target,minutes_target = NULL,k = 3) {
  remaining <- seq_len(nrow(pool)); answer <- integer()
  w <- abs(pool$war-war_target)
  m <- if (is.null(minutes_target)) NULL else abs(pool$minutes-minutes_target)
  while (length(remaining) && length(answer)<k) {
    if (!is.null(m)) {
      tied <- remaining[abs(m[remaining]-min(m[remaining])) <= 1e-8]
      tied <- tied[abs(w[tied]-min(w[tied])) <= 1e-12]
    } else tied <- remaining[abs(w[remaining]-min(w[remaining])) <= 1e-12]
    selected <- tied[order(pool$draft_year[tied],pool$profile_id[tied])]
    answer <- c(answer,selected); remaining <- remaining[!remaining %in% selected]
  }
  head(answer,k)
}
calibrate_independently <- function(pool) {
  wg <- mg <- numeric(nrow(pool))
  for (i in seq_len(nrow(pool))) {
    other <- pool[-i, ]
    wg[i] <- min(abs(other$war-pool$war[i]))
    subset <- other[abs(other$war-pool$war[i]) <= wg[i]+.1+1e-12, ]
    j <- rank_independently(subset,pool$war[i],pool$minutes[i],1)
    mg[i] <- abs(subset$minutes[j]-pool$minutes[i])
  }
  c(war = max(.25,as.numeric(quantile(wg,.95))),minutes = as.numeric(quantile(mg,.95)))
}
# Triangular barycentric membership independently checks the production edge test.
inside_independently <- function(war,minutes,pool) {
  x <- as.matrix(pool[c("war","minutes")]); scales <- apply(x,2,sd)
  x <- sweep(x,2,scales,"/"); target <- c(war,minutes)/scales
  hull <- x[chull(x), ,drop = FALSE]
  for (i in 2:(nrow(hull)-1)) {
    triangle <- rbind(hull[1, ],hull[i, ],hull[i+1, ])
    matrix <- rbind(t(triangle),rep(1,3))
    if (abs(det(matrix))<1e-12) next
    weights <- solve(matrix,c(target,1))
    if (all(weights >= -1e-9)) return(TRUE)
  }
  FALSE
}
full_cal <- calibrate_independently(library); train_cal <- calibrate_independently(train)
full_war <- lm(war ~ log(pick),data = library); full_minutes <- lm(minutes ~ log(pick),data = library)
dev_war <- lm(war ~ log(pick),data = train); dev_minutes <- lm(minutes ~ log(pick),data = train)
full_targets <- tibble(pick = 1:60,war = as.numeric(predict(full_war,tibble(pick = 1:60))),
                      minutes = as.numeric(predict(full_minutes,tibble(pick = 1:60))))
for (slot in 1:60) {
  record <- output$picks[[slot]]; target <- full_targets[slot, ]
  close(record$target$expected_war,original$picks$expected_war[slot])
  close(record$target$diagnostic_fitted_minutes,target$minutes)
  close(record$war_gap_ceiling,full_cal["war"])
  close(record$minutes_gap_ceiling,full_cal["minutes"])
  stopifnot(is.null(record$target$rate_target),record$target$joint_target_feasible == inside_independently(target$war,target$minutes,library))
  baseline <- rank_independently(library,record$target$expected_war, k = 3)
  stopifnot(record$baseline_reference$profile_id == library$profile_id[baseline[1]])
  independent_war_support <- record$target$expected_war >= min(library$war) && record$target$expected_war <= max(library$war) &&
    min(abs(library$war-record$target$expected_war)) <= full_cal["war"]
  stopifnot(record$baseline_reference$war_support$supported == independent_war_support)
  within <- library[abs(library$war-record$target$expected_war) <= min(abs(library$war-record$target$expected_war))+.1+1e-12, ]
  ranked <- if (record$primary_method == "nearest_fitted_war") library[baseline, ] else {
    within[rank_independently(within,record$target$expected_war,target$minutes,3), ]
  }
  stopifnot(record$n_inside_war_caliper == nrow(within),length(record$alternatives) == nrow(ranked))
  for (i in seq_len(nrow(ranked))) {
    candidate <- record$alternatives[[i]]
    stopifnot(candidate$profile_id == ranked$profile_id[i],candidate$from_selected_slot == (ranked$pick[i] == slot))
    close(candidate$war,ranked$war[i]); close(candidate$minutes,ranked$minutes[i])
    if (is.finite(ranked$lebron[i])) close(candidate$lebron,ranked$lebron[i]) else stopifnot(is.null(candidate$lebron))
    close(candidate$war_gap,ranked$war[i]-record$target$expected_war)
    close(candidate$minutes_gap,ranked$minutes[i]-target$minutes)
    close(candidate$minutes_minus_observed_slot_mean,ranked$minutes[i]-mean(all$minutes[all$pick == slot]))
    stopifnot(candidate$within_war_support == (independent_war_support && abs(ranked$war[i]-record$target$expected_war)<=full_cal["war"]))
    stopifnot(candidate$within_minutes_support == (abs(ranked$minutes[i]-target$minutes) <= full_cal["minutes"]))
    if (candidate$minutes == 0) stopifnot(is.null(candidate$lebron),candidate$rate_support == "undefined_no_minutes")
  }
  if (record$status == "supported_illustration") stopifnot(record$selected_candidate_id == record$alternatives[[1]]$profile_id)
  for (bound in c("low","high")) {
    pair <- record$target_uncertainty[[paste0("paired_draw_near_",bound,"_WAR_limit")]]
    # Both coordinates must come from one actual class draw, verified below.
    stopifnot(pair$draw_index>=1,pair$draw_index<=2000)
  }
}
stopifnot(output$picks[[1]]$baseline_reference$player == "Jae Crowder",
          output$picks[[56]]$baseline_reference$player == "Frank Ntilikina",
          output$picks[[60]]$baseline_reference$player == "Chris McCullough",
          output$picks[[56]]$observed_slot$fitted_target_outside_observed_war_range,
          !output$picks[[56]]$baseline_reference$pick == 56)

# Reconstruct every evaluated name/policy and score on the same 178 complete cases.
cases <- read_csv("data/private/.source-expected-pick-policy-cases.csv",show_col_types = FALSE)
stopifnot(nrow(cases) == 178,identical(sort(cases$profile_id),sort(test$profile_id)))
for (i in seq_len(nrow(cases))) {
  row <- cases[i, ]; actual <- test[test$profile_id == row$profile_id, ]
  w <- as.numeric(predict(dev_war,data.frame(pick = row$pick)))
  m <- as.numeric(predict(dev_minutes,data.frame(pick = row$pick)))
  base <- train[rank_independently(train,w,k = 1), ]
  subset <- train[abs(train$war-w) <= min(abs(train$war-w))+.1+1e-12, ]
  joint <- subset[rank_independently(subset,w,m,1), ]
  supported <- inside_independently(w,m,train) && abs(joint$war-w)<=train_cal["war"] && abs(joint$minutes-m)<=train_cal["minutes"]
  emitted <- if (supported) joint else base
  stopifnot(row$baseline_id == base$profile_id,row$emitted_id == emitted$profile_id,
            row$proposal_status == if (supported) "supported_joint_proposal" else "war_only_fallback")
  close(row$baseline_war_sq_error,(base$war-actual$war)^2,tolerance = 1e-5)
  close(row$emitted_war_sq_error,(emitted$war-actual$war)^2,tolerance = 1e-5)
  close(row$baseline_minutes_sq_error,(base$minutes-actual$minutes)^2,tolerance = .01)
  close(row$emitted_minutes_sq_error,(emitted$minutes-actual$minutes)^2,tolerance = .01)
}
metrics <- output$held_out_validation$metrics
close(metrics$baseline_war_rmse,sqrt(mean(cases$baseline_war_sq_error)))
close(metrics$emitted_war_rmse,sqrt(mean(cases$emitted_war_sq_error)))
close(metrics$baseline_minutes_rmse,sqrt(mean(cases$baseline_minutes_sq_error)))
close(metrics$emitted_minutes_rmse,sqrt(mean(cases$emitted_minutes_sq_error)))
close(metrics$baseline_war_rmse,4.606672,tolerance = 1e-6)
close(metrics$fitted_war_rmse,4.604583,tolerance = 1e-6)
class_differences <- tapply(cases$emitted_minutes_sq_error-cases$baseline_minutes_sq_error,cases$draft_year,mean)
raw_minutes <- as.numeric(predict(dev_minutes,data.frame(pick = cases$pick)))
raw_minutes_error <- sqrt(mean((raw_minutes-cases$observed_minutes)^2))
mean_minutes_error <- sqrt(mean((mean(train$minutes)-cases$observed_minutes)^2))
close(metrics$fitted_minutes_rmse,raw_minutes_error)
close(metrics$training_mean_minutes_rmse,mean_minutes_error)
independent_gates <- list(war_rmse_within_locked_margin = sqrt(mean(cases$emitted_war_sq_error)) <= sqrt(mean(cases$baseline_war_sq_error))+.05,
  pooled_minutes_improved = mean(cases$emitted_minutes_sq_error)<mean(cases$baseline_minutes_sq_error),
  two_of_three_classes_minutes_improved = sum(class_differences<0)>=2,
  fitted_minutes_beats_training_mean = raw_minutes_error<mean_minutes_error,
  full_display_joint_targets_feasible = all(vapply(seq_len(60),function(i) inside_independently(full_targets$war[i],full_targets$minutes[i],library),logical(1))))
stopifnot(identical(output$promotion_gates,independent_gates),metrics$n == 178,metrics$library_n == 650)

# Independent joint response draw reconstruction checks all existing WAR limits
# and the actual paired coordinates exported as illustrative uncertainty cases.
set.seed(original$meta$bootstrap_seed)
classes <- sort(unique(library$draft_year)); indices <- split(seq_len(nrow(library)),library$draft_year)
war_draws <- minute_draws <- matrix(NA_real_,2000,60)
grid <- model.matrix(~log(pick),data.frame(pick = 1:60))
for (i in 1:2000) {
  sampled <- unlist(indices[as.character(sample(classes,14,replace = TRUE))],use.names = FALSE)
  x <- model.matrix(~log(pick),library[sampled, ])
  # QR rather than the production cross-product solver.
  coefficients <- qr.coef(qr(x),as.matrix(library[sampled,c("war","minutes")]))
  predicted <- grid %*% coefficients
  war_draws[i, ] <- predicted[,1]; minute_draws[i, ] <- predicted[,2]
}
for (slot in 1:60) {
  record <- output$picks[[slot]]
  close(c(record$target$war_low,record$target$war_high),quantile(war_draws[,slot],c(.025,.975),names = FALSE))
  close(c(record$target$minutes_low,record$target$minutes_high),quantile(minute_draws[,slot],c(.025,.975),names = FALSE))
  for (bound in c("low","high")) {
    pair <- record$target_uncertainty[[paste0("paired_draw_near_",bound,"_WAR_limit")]]
    close(c(pair$war,pair$minutes),c(war_draws[pair$draw_index,slot],minute_draws[pair$draw_index,slot]))
    w <- war_draws[pair$draw_index,slot]; m <- minute_draws[pair$draw_index,slot]
    base <- library[rank_independently(library,w,k = 1), ]
    subset <- library[abs(library$war-w)<=min(abs(library$war-w))+.1+1e-12, ]
    joint <- subset[rank_independently(subset,w,m,1), ]
    supported <- inside_independently(w,m,library) && abs(joint$war-w)<=full_cal["war"] && abs(joint$minutes-m)<=full_cal["minutes"]
    expected_id <- if (all(unlist(independent_gates)) && supported) joint$profile_id else base$profile_id
    stopifnot(pair$reference_id == expected_id)
  }
}

# Boundary support is exercised without inventing released player data.
cal <- expected_calibration(library)
forced <- cal; forced$minutes_gap_ceiling <- 0
fallback <- expected_proposal(output$picks[[1]]$target$expected_war,full_targets$minutes[1],library,forced)
stopifnot(fallback$status == "war_only_fallback",fallback$emitted_id == fallback$baseline_id)
outside <- expected_proposal(max(library$war)+100,mean(library$minutes),library,cal)
stopifnot(!outside$inside_hull,outside$status == "no_supported_reference",is.null(outside$emitted_id))
for (target in c(min(library$war)-.01,max(library$war)+.01)) {
  proposed <- expected_proposal(target,mean(library$minutes),library,cal)
  nearest <- library[rank_independently(library,target,k = 1), ]
  baseline_support <- expected_war_support(target,library,cal)
  alternative_support <- expected_war_support(target,library,cal,nearest$war)
  stopifnot(!baseline_support$supported,!alternative_support$supported,
            proposed$status == "no_supported_reference",is.null(proposed$emitted_id),
            baseline_support$reason == "war_target_outside_library_range")
}
stopifnot(expected_war_support(min(library$war),library,cal)$supported,
          expected_war_support(max(library$war),library,cal)$supported)
distinct <- sort(unique(library$war)); widest <- which.max(diff(distinct))
isolated <- mean(distinct[c(widest,widest+1)])
isolated_minutes <- mean(library$minutes[match(distinct[c(widest,widest+1)],library$war)])
stopifnot(min(abs(library$war-isolated)) > cal$war_gap_ceiling)
unsupported_interior <- expected_proposal(isolated,isolated_minutes,library,cal)
stopifnot(unsupported_interior$inside_hull,unsupported_interior$status == "no_supported_reference",is.null(unsupported_interior$emitted_id),
          expected_war_support(isolated,library,cal)$reason == "nearest_war_gap_above_support")
empty <- expected_proposal(1,1000,library[0, ],cal)
stopifnot(empty$status == "unavailable",is.null(empty$emitted_id))
zero <- library[library$minutes == 0, ][1, ]
zero_person <- expected_person(zero,0,0,0)
stopifnot(is.na(zero_person$lebron),zero_person$rate_support == "undefined_no_minutes")
message("Validated all 60 fitted anchors/references, 828-profile zero-inclusive library, 178 emitted held-out policies, joint feasibility/support, paired uncertainty and fallback boundaries independently.")
write_json(list(status = "passed",schema_version = output$schema_version,slots = 60,complete_library = 828,
  held_out_selections = 178,training_library = 650,zero_minute_outcomes_in_library = 93,
  actual_exposure_policy_gates = output$promotion_gates,technical_approval = "Pending the retained five reviewers; executable tests do not grant approval"),
  "data/results/expected-pick-reference-validation.json",pretty = TRUE,auto_unbox = TRUE)
