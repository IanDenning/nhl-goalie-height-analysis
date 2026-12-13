# Data

The data files are **not included** in this repository. All data comes from [MoneyPuck.com](https://moneypuck.com/data.htm) and is free to download there for non-commercial use. Please credit MoneyPuck.com if you use it.

## Files to download

Download these from [moneypuck.com/data.htm](https://moneypuck.com/data.htm) and save them in this folder with these exact names:

| Save as | What it is | Where on MoneyPuck |
|---|---|---|
| `goalies_2008_to_2024.csv` | Regular-season goalie statistics, 2008–2024 (one row per goalie, season, and game situation) | Goalie data, regular season, 2008–2024 seasons |
| `allPlayersLookup.csv` | Biographical data for all players, including height | "All players lookup" |

MoneyPuck's data dictionaries, which define every variable, are linked on the same page.

## Generated file

`goalies_final.csv` (675 goalie-seasons × 12 variables) is created by running `scripts/01_wrangling.R`. It isn't hosted here, but it's available on request.
