# =============================================================================
# 01_wrangling.R
# Does Height Matter for NHL Goalies?
# Author: Ian Denning
#
# Builds the analysis dataset (data/goalies_final.csv) from two MoneyPuck files.
# Data source: MoneyPuck.com (https://moneypuck.com/data.htm)
# See data/README.md for which files to download and where to put them.
#
# Run from the repository root:  Rscript scripts/01_wrangling.R
# =============================================================================

library(tidyverse)

# -----------------------------------------------------------------------------
# Load raw data
# -----------------------------------------------------------------------------

# goalie regular season statistics, 2008-2024 (one row per goalie, season, situation)
goalies <- read.csv("data/goalies_2008_to_2024.csv")

# biographical data for all NHL players (includes height)
players <- read.csv("data/allPlayersLookup.csv")

# -----------------------------------------------------------------------------
# Step 1: keep "all" situations only (full season, every game state)
# -----------------------------------------------------------------------------
goalies_all <- goalies |>
  filter(situation == "all")

# -----------------------------------------------------------------------------
# Step 2: keep goalies only from the player lookup
# -----------------------------------------------------------------------------
goalies_lookup <- players |>
  filter(position == "G")

# -----------------------------------------------------------------------------
# Step 3: join performance and biographical data on playerId
# -----------------------------------------------------------------------------
goalies_joined <- left_join(goalies_all, goalies_lookup, by = "playerId")

# -----------------------------------------------------------------------------
# Step 4: convert height from a string (6' 4") to centimeters
# -----------------------------------------------------------------------------
goalies_joined <- goalies_joined |>
  mutate(
    # remove everything after the apostrophe (inclusive) to get feet
    feet = as.numeric(str_replace(height, "'.*", "")),
    # remove feet and quotes to get inches
    inches = as.numeric(str_replace(height, ".*'\\s*", "") |>
                          str_replace("\"", "")),
    # convert feet and inches to centimeters (1 inch = 2.54 cm)
    height_cm = (feet * 12 + inches) * 2.54)

# -----------------------------------------------------------------------------
# Step 5: height groups using the IQR (Q1 = 185.4 cm, Q3 = 190.5 cm)
# -----------------------------------------------------------------------------
goalies_joined <- goalies_joined |>
  mutate(height_cat = case_when(
    height_cm < 185.4  ~ "Short",
    height_cm <= 190.5 ~ "Average",
    height_cm > 190.5  ~ "Tall"))

# -----------------------------------------------------------------------------
# Step 6: performance metrics
#   GSAx = expected goals against - actual goals against
#   per-60 rates = (variable / icetime in seconds) * 3600
# -----------------------------------------------------------------------------
goalies_joined <- goalies_joined |>
  mutate(
    GSAx = round(xGoals - goals, 2),
    goals_allowed_per60 = round((goals / icetime) * 3600, 2),
    xGoals_per60 = round((xGoals / icetime) * 3600, 2),
    ongoal_per60 = round((ongoal / icetime) * 3600, 2))

# -----------------------------------------------------------------------------
# Step 7: 30-game minimum, drop missing heights, keep analysis variables
# -----------------------------------------------------------------------------
goalies_final <- goalies_joined |>
  filter(games_played >= 30) |>
  filter(!is.na(height_cm)) |>
  select(playerId, name.x, season, team.x, games_played, icetime,
         height_cm, height_cat, GSAx, goals_allowed_per60,
         xGoals_per60, ongoal_per60)

# check: expect 675 rows, 12 columns, 0 missing values
dim(goalies_final)
sum(is.na(goalies_final))
count(goalies_final, height_cat)

write.csv(goalies_final, "data/goalies_final.csv", row.names = FALSE)
