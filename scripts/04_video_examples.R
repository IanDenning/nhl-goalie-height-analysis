# =============================================================================
# 04_video_examples.R
# Real-goalie examples for the YouTube video:
#   1. Best and worst GSAx seasons, run through the full linear model
#   2. Mixed models with height in centimeters (GSAx and goals allowed / 60),
#      used to compare the tallest and shortest goalies at the same workload
# Reads data/goalies_final.csv (made by 01_wrangling.R)
# =============================================================================

library(tidyverse)
library(lme4)

goalies_final <- read.csv("data/goalies_final.csv") |>
  mutate(height_cat = factor(height_cat, levels = c("Average", "Short", "Tall")))

# helpers: 193.04 cm -> 6'4", and MoneyPuck season 2015 -> "2015-16"
to_ft_in <- function(cm) {
  inches <- round(cm / 2.54)
  paste0(inches %/% 12, "'", inches %% 12, "\"")
}
season_label <- function(s) paste0(s, "-", sprintf("%02d", (s + 1) %% 100))

# -----------------------------------------------------------------------------
# 1. Best and worst seasons through the full model
# -----------------------------------------------------------------------------
full_model <- lm(GSAx ~ height_cat + games_played + ongoal_per60, data = goalies_final)
round(coef(full_model), 3)

extremes <- goalies_final |>
  filter(GSAx == max(GSAx) | GSAx == min(GSAx)) |>
  mutate(
    predicted = predict(full_model, newdata = pick(everything())),
    miss = GSAx - predicted,
    season = season_label(season),
    height = to_ft_in(height_cm)) |>
  select(name.x, season, team.x, height, height_cat, games_played,
         ongoal_per60, GSAx, predicted, miss)

extremes |> mutate(across(where(is.numeric), \(x) round(x, 2)))

# -----------------------------------------------------------------------------
# 2. Mixed models with height in centimeters
# -----------------------------------------------------------------------------
mixed_cm_gsax <- lmer(GSAx ~ height_cm + games_played + ongoal_per60 + (1 | playerId),
                      data = goalies_final)
mixed_cm_ga60 <- lmer(goals_allowed_per60 ~ height_cm + games_played + ongoal_per60 + (1 | playerId),
                      data = goalies_final)

# fixed effects with normal-approximation p-values (same approach as 03_modeling.R)
fixed_table <- function(m) {
  s <- coef(summary(m))
  tibble(term = rownames(s), estimate = s[, "Estimate"], se = s[, "Std. Error"],
         p = 2 * pnorm(-abs(s[, "t value"])))
}
fixed_table(mixed_cm_gsax) |> mutate(across(where(is.numeric), \(x) round(x, 4)))
fixed_table(mixed_cm_ga60) |> mutate(across(where(is.numeric), \(x) round(x, 4)))

# tallest and shortest goalies in the data (one row per goalie)
height_extremes <- goalies_final |>
  distinct(playerId, name.x, height_cm) |>
  filter(height_cm == max(height_cm) | height_cm == min(height_cm)) |>
  arrange(desc(height_cm))
height_extremes   # if there are ties, pick the best-known name from each end

# same workload for both: the median season in the data
workload <- goalies_final |>
  summarise(games_played = median(games_played), ongoal_per60 = median(ongoal_per60))
workload

# re.form = NA: the population-level prediction, so only height differs
height_compare <- height_extremes |>
  cross_join(workload) |>
  mutate(
    height = to_ft_in(height_cm),
    pred_gsax = predict(mixed_cm_gsax, newdata = pick(everything()), re.form = NA),
    pred_ga60 = predict(mixed_cm_ga60, newdata = pick(everything()), re.form = NA))

height_compare |> mutate(across(where(is.numeric), \(x) round(x, 2)))

# -----------------------------------------------------------------------------
# 3. Shuffle (permutation) test for the Tall coefficient
# Shuffle the height labels so height has nothing to do with GSAx, refit the
# full model, and record the Tall coefficient. The share of shuffles at least
# as extreme as the real one (either direction) is the permutation p-value.
# -----------------------------------------------------------------------------
set.seed(2026)
observed_tall <- coef(full_model)[["height_catTall"]]

shuffled_tall <- map_dbl(1:10000, \(i) {
  goalies_final |>
    mutate(height_cat = sample(height_cat)) |>
    lm(GSAx ~ height_cat + games_played + ongoal_per60, data = _) |>
    coef() |>
    pluck("height_catTall")
})

mean(abs(shuffled_tall) >= abs(observed_tall))   # about 0.11, matching the regression p-value

tibble(tall_coef = shuffled_tall) |>
  ggplot(aes(tall_coef)) +
  geom_histogram(bins = 60) +
  geom_vline(xintercept = c(-observed_tall, observed_tall), linetype = "dashed") +
  labs(x = "Tall coefficient after shuffling height labels", y = "Shuffles",
       title = "10,000 shuffles: how often does luck alone produce a 1.8-goal tall effect?")
