# =============================================================================
# 02_eda.R
# Does Height Matter for NHL Goalies?
# Author: Ian Denning
#
# Exploratory data analysis: summary statistics, distributions, group
# comparisons, and correlations. Saves figures to figures/.
# Requires data/goalies_final.csv (created by scripts/01_wrangling.R).
#
# Run from the repository root:  Rscript scripts/02_eda.R
# =============================================================================

library(tidyverse)

goalies_final <- read.csv("data/goalies_final.csv")

# consistent colors for the height groups across every plot
height_colors <- c("Short" = "dodgerblue",
                   "Average" = "lightgreen",
                   "Tall" = "pink")

plot_subtitle <- "NHL Goalies with at least 30 Games Played (2008-2024)"

# -----------------------------------------------------------------------------
# Summary statistics
# -----------------------------------------------------------------------------
goalies_final |>
  select(GSAx, goals_allowed_per60, xGoals_per60, ongoal_per60, height_cm) |>
  summary()

# -----------------------------------------------------------------------------
# Distributions
# -----------------------------------------------------------------------------
p_gsax <- ggplot(goalies_final) +
  geom_histogram(aes(x = GSAx), binwidth = 3,
                 color = "white", fill = "dodgerblue") +
  labs(title = "Distribution of Goals Saved Above Expected (GSAx)",
       subtitle = plot_subtitle, x = "GSAx", y = "Count") +
  theme_minimal()
ggsave("figures/dist_gsax.png", p_gsax, width = 7, height = 4, dpi = 150)

p_ga60 <- ggplot(goalies_final) +
  geom_histogram(aes(x = goals_allowed_per60), binwidth = 0.15,
                 color = "white", fill = "aquamarine4") +
  labs(title = "Distribution of Goals Allowed Per 60 Minutes",
       subtitle = plot_subtitle, x = "goals_allowed_per60", y = "Count") +
  theme_minimal()
ggsave("figures/dist_goals_allowed_per60.png", p_ga60, width = 7, height = 4, dpi = 150)

p_xg60 <- ggplot(goalies_final) +
  geom_histogram(aes(x = xGoals_per60), binwidth = 0.15,
                 color = "white", fill = "mediumpurple") +
  labs(title = "Distribution of Expected Goals Against Per 60 Minutes",
       subtitle = plot_subtitle, x = "xGoals_per60", y = "Count") +
  theme_minimal()
ggsave("figures/dist_xgoals_per60.png", p_xg60, width = 7, height = 4, dpi = 150)

p_sog60 <- ggplot(goalies_final) +
  geom_histogram(aes(x = ongoal_per60), binwidth = 1,
                 color = "white", fill = "coral") +
  labs(title = "Distribution of Shots on Goal Per 60 Minutes",
       subtitle = plot_subtitle, x = "ongoal_per60", y = "Count") +
  theme_minimal()
ggsave("figures/dist_ongoal_per60.png", p_sog60, width = 7, height = 4, dpi = 150)

p_heightcat <- ggplot(goalies_final) +
  geom_bar(aes(x = height_cat, fill = height_cat)) +
  scale_fill_manual(values = height_colors) +
  labs(title = "Distribution of Goalie Height Categories (2008-2024)",
       x = "Height Category", y = "Number of Goalie-Seasons") +
  theme_minimal()
ggsave("figures/dist_height_cat.png", p_heightcat, width = 7, height = 4, dpi = 150)

# -----------------------------------------------------------------------------
# Relationships: GSAx and goals allowed per 60 by height group
# -----------------------------------------------------------------------------
set.seed(322)  # jitter is random; fix it so the saved figures reproduce

p_gsax_box <- ggplot(goalies_final) +
  geom_boxplot(aes(x = height_cat, y = GSAx, fill = height_cat)) +
  geom_jitter(aes(x = height_cat, y = GSAx), alpha = 0.2, height = 0) +
  scale_fill_manual(values = height_colors) +
  labs(title = "GSAx by Goalie Height Group",
       subtitle = plot_subtitle,
       x = "Height Group", y = "GSAx (Goals Saved Above Expected)") +
  theme_minimal()
ggsave("figures/gsax_by_height.png", p_gsax_box, width = 7, height = 5, dpi = 150)

goalies_final |>
  group_by(height_cat) |>
  summarize(
    n = n(),
    mean_GSAx = round(mean(GSAx), 2),
    median_GSAx = round(median(GSAx), 2),
    sd_GSAx = round(sd(GSAx), 2))

p_ga60_box <- ggplot(goalies_final) +
  geom_boxplot(aes(x = height_cat, y = goals_allowed_per60, fill = height_cat)) +
  geom_jitter(aes(x = height_cat, y = goals_allowed_per60), alpha = 0.2, height = 0) +
  scale_fill_manual(values = height_colors) +
  labs(title = "Goals Allowed Per 60 Minutes by Goalie Height Group",
       subtitle = plot_subtitle,
       x = "Height Group", y = "Goals Allowed Per 60 Minutes") +
  theme_minimal()
ggsave("figures/goals_allowed_per60_by_height.png", p_ga60_box, width = 7, height = 5, dpi = 150)

goalies_final |>
  group_by(height_cat) |>
  summarize(
    n = n(),
    mean_GA60 = round(mean(goals_allowed_per60), 2),
    median_GA60 = round(median(goals_allowed_per60), 2),
    sd_GA60 = round(sd(goals_allowed_per60), 2))

# -----------------------------------------------------------------------------
# Correlation matrix
# -----------------------------------------------------------------------------
goalies_final |>
  select(GSAx, goals_allowed_per60, xGoals_per60, ongoal_per60, height_cm) |>
  cor() |>
  round(2)
