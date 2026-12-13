# =============================================================================
# 03_modeling.R
# Does Height Matter for NHL Goalies?
# Author: Ian Denning
#
# Linear regression models predicting GSAx, compared with adjusted R-squared,
# RMSE, and 5-fold cross-validation. Saves the predicted vs. observed plot.
# Requires data/goalies_final.csv (created by scripts/01_wrangling.R).
#
# Run from the repository root:  Rscript scripts/03_modeling.R
# =============================================================================

library(tidyverse)

goalies_final <- read.csv("data/goalies_final.csv")

# -----------------------------------------------------------------------------
# Models
# height_cat is text, so R uses Average (first alphabetically) as the
# reference group: the Short and Tall coefficients are differences vs. Average.
#
# goals_allowed_per60 and xGoals_per60 are left out on purpose: GSAx is built
# from goals and xGoals, so they would leak the outcome into the predictors.
# -----------------------------------------------------------------------------

# Model 1: height category only (the F-test is a one-way ANOVA across groups)
simple_model1_height_cat <- lm(GSAx ~ height_cat, data = goalies_final)
summary(simple_model1_height_cat)

# Model 2: height as a numeric variable (cm)
simple_model2_height_cm <- lm(GSAx ~ height_cm, data = goalies_final)
summary(simple_model2_height_cm)

# Model 3: height category, controlling for workload and shot volume
full_model <- lm(GSAx ~ height_cat + games_played + ongoal_per60, data = goalies_final)
summary(full_model)

# -----------------------------------------------------------------------------
# Performance: adjusted R-squared and RMSE
# -----------------------------------------------------------------------------
summary(simple_model1_height_cat)$adj.r.squared
summary(simple_model2_height_cm)$adj.r.squared
summary(full_model)$adj.r.squared

sqrt(mean(resid(simple_model1_height_cat)^2))
sqrt(mean(resid(simple_model2_height_cm)^2))
sqrt(mean(resid(full_model)^2))

# Baseline: standard deviation of GSAx (the error from predicting the mean for everyone)
sd(goalies_final$GSAx)

# -----------------------------------------------------------------------------
# Predicted vs. observed GSAx (full model)
# -----------------------------------------------------------------------------
p_pred <- goalies_final |>
  mutate(predicted = predict(full_model)) |>
  ggplot(aes(x = predicted, y = GSAx)) +
  geom_point(aes(color = height_cat), alpha = 0.6) +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  scale_color_manual(values = c("Short" = "dodgerblue",
                                "Average" = "lightgreen",
                                "Tall" = "pink")) +
  labs(title = "Predicted vs. Observed GSAx (Full Model)",
       subtitle = "NHL Goalies with at least 30 Games Played (2008-2024)",
       x = "Predicted GSAx", y = "Observed GSAx", color = "Height Category") +
  theme_minimal()
ggsave("figures/predicted_vs_observed.png", p_pred, width = 8, height = 5, dpi = 150)

# -----------------------------------------------------------------------------
# 5-fold cross-validation (full model)
# -----------------------------------------------------------------------------
k = 5
set.seed(322)

shuffled_data <- goalies_final |>
  mutate(folds = sample(rep(1:k, length.out = n())))

perf_k <- NULL

for(i in 1:k){
  # train on 4 folds, test on the remaining fold
  train_data <- shuffled_data |> filter(folds != i)
  test_data <- shuffled_data |> filter(folds == i)

  training_model <- lm(GSAx ~ height_cat + games_played + ongoal_per60, data = train_data)

  # RMSE on the held-out fold
  perf_k[i] <- sqrt(mean((test_data$GSAx - predict(training_model, newdata = test_data))^2))
}

perf_k
mean(perf_k)
sd(perf_k)
