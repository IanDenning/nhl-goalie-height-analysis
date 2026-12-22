# Does Height Matter for NHL Goalies?

It's no secret that scouts and coaches have long favored tall goaltenders. This project tests whether that preference shows up in performance: **is there a meaningful difference in Goals Saved Above Expected (GSAx) between short, average-height, and tall NHL goalies from the 2008–2024 regular seasons?**

**Short answer: no.** Tall goalies post a slightly higher average GSAx, but the gap is small, isn't statistically significant, and knowing a goalie's height barely improves predictions of his performance.

**Watch the video:** [Does Height Matter for NHL Goalies?](https://www.youtube.com/watch?v=FNtLScCLzKY) (YouTube, 9 min) walks through the full analysis, including how the models work.

*Data: [MoneyPuck.com](https://moneypuck.com). Built in R (tidyverse).*

---

## Data

- **Source:** two public datasets from [MoneyPuck](https://moneypuck.com/data.htm): regular-season goalie statistics (2008–2024) and the all-players lookup (biographical data, including height). See [`data/README.md`](data/README.md) for how to download them.
- **Unit of analysis:** one goalie-season. Only seasons with **30+ games played** are kept, which gives **675 goalie-seasons from 148 goalies**.
- **Height groups:** based on the interquartile range of goalie height.

| Group | Height | Goalie-seasons |
|---|---|---|
| Short | < 185.4 cm (below Q1) | 75 |
| Average | 185.4–190.5 cm | 441 |
| Tall | > 190.5 cm (above Q3) | 159 |

- **Outcome: GSAx** = expected goals against − actual goals against. Positive means the goalie allowed fewer goals than the quality of shots he faced would predict. Unlike save percentage or GAA, GSAx accounts for shot quality.

## Exploratory findings

<p align="center"><img src="figures/gsax_by_height.png" width="620"></p>

| Group | Mean GSAx | Median GSAx | SD |
|---|---|---|---|
| Average | 1.15 | 0.81 | 12.65 |
| Short | 1.36 | 1.14 | 13.19 |
| Tall | **3.29** | 1.61 | 13.22 |

- Tall goalies have the highest mean GSAx, but the difference (~2 goals per season) is tiny next to the spread within each group (SD ≈ 13).
- Goals allowed per 60 minutes is nearly identical across groups (2.67–2.71).
- Height in cm has almost no linear relationship with GSAx (r = 0.07).

## Modeling

Three linear regression models predict GSAx:

| Model | Adj. R² | RMSE |
|---|---|---|
| Baseline (predict the mean) | — | 12.86 |
| Height category only | 0.002 | 12.81 |
| Height (cm) only | 0.004 | 12.81 |
| Height category + games played + shots on goal per 60 | 0.079 | 12.29 |
| Same model, 5-fold cross-validation | — | 12.36 |

<p align="center"><img src="figures/predicted_vs_observed.png" width="680"></p>

- **Height group isn't significant.** On its own, height group doesn't separate goalies (F-test across the three groups, p = 0.19). In the full model, Tall vs. Average is +1.8 GSAx (p = 0.11) and Short vs. Average is +1.2 (p = 0.45).
- **Height barely improves prediction.** A height-only model reduces the typical error by about 0.05 goals compared with guessing the league average.
- **Games played is the only significant predictor** (+0.31 GSAx per game, p < 0.001), most likely because better goalies earn more starts, not because workload makes goalies better.
- **The model isn't overfitting; it's underfitting.** Cross-validated RMSE (12.36) ≈ training RMSE (12.29). The predictors simply don't carry much information about GSAx.
- **Height adds nothing beyond the controls.** A nested F-test comparing the full model with and without height group gives p = 0.25.

## Robustness checks

Two follow-up questions, two more models. Neither changes the answer.

| Predictor | Full model (GSAx) | Mixed model (GSAx) | Goals allowed / 60 |
|---|---|---|---|
| Short (vs. Average) | 1.16 (p = 0.45) | 0.88 (p = 0.60) | −0.06 (p = 0.12) |
| Tall (vs. Average) | 1.82 (p = 0.11) | 2.05 (p = 0.11) | −0.02 (p = 0.42) |
| Games played | **0.31 (p < 0.001)** | **0.30 (p < 0.001)** | **−0.008 (p < 0.001)** |
| Shots on goal / 60 | 0.10 (p = 0.63) | 0.07 (p = 0.73) | **0.08 (p < 0.001)** |
| Fit | Adj. R² = 0.079 | ICC = 0.04 | Adj. R² = 0.31 |

*For goals allowed per 60, lower is better.*

- **Repeated goalies.** The 675 seasons come from only 148 goalies, so a mixed model (`lme4`) gives each goalie his own random intercept. Height group is still not significant (likelihood-ratio test, p = 0.26). Only about 4% of the variation in GSAx comes from who the goalie is (ICC = 0.04): the rest is season-to-season noise. Mixed-model p-values use a normal approximation.
- **Actual goals allowed.** Swapping GSAx for goals allowed per 60, height group still isn't significant (F-test p = 0.69 on its own). Adding controls raises R² to 0.31, but that comes from shots faced (more shots, more goals) and games played, not height.

### Height as a number, not a group

The same mixed model with height in centimeters instead of three groups (fixed effects; each goalie has a random intercept):

| Predictor | GSAx | Goals allowed / 60 |
|---|---|---|
| Height (per cm) | 0.19 (p = 0.11) | −0.0025 (p = 0.48) |
| Games played | **0.30 (p < 0.001)** | **−0.007 (p < 0.001)** |
| Shots on goal / 60 | 0.08 (p = 0.73) | **0.08 (p < 0.001)** |

Neither height effect is significant. At the same workload (the median season: 46 games, 30.1 shots on goal per 60), the tallest goalies in the data (Ben Bishop, Mikko Koskinen, 6'7") are predicted at +3.4 GSAx and 2.69 goals allowed per 60, and the shortest (Chris Osgood, Vesa Toskala, Jhonas Enroth, 5'10") at −1.1 and 2.74. That's about 4.5 goals a season across the biggest height gap in the league, next to a typical season-to-season spread of about 13.

### The model on real seasons

The best season in the data, Juuse Saros (5'11", Short) in 2022-23 at +46.7 GSAx, was predicted by the full model at +7.6. The worst, Philipp Grubauer (6'1", Average) in 2021-22 at −33.7, was predicted at +3.2. The model puts the two seasons about 4 goals apart; they were 80 apart. Both of these, and the height comparison above, are in `scripts/04_video_examples.R`.

### Shuffle test

Shuffling the height labels 10,000 times and refitting the full model gives a Tall coefficient at least as large as the observed +1.8 (in either direction) in about 11% of shuffles, matching the regression p-value of 0.11. Also in `scripts/04_video_examples.R`.

## Limitations

- **Survivorship and selection bias.** Only goalies good enough to play 30+ games are included. If scouts prefer tall goalies, the short goalies who reach the NHL may be unusually talented, and tall goalies may get more chances to stick after rough seasons.
- **Team defense and system effects** beyond shot quality aren't accounted for.
- **Unequal group sizes**, especially the small Short group (n = 75).

## Repository structure

```
├── data/                 # not tracked; see data/README.md for downloads
├── figures/              # plots generated by the scripts
├── scripts/
│   ├── 01_wrangling.R    # builds data/goalies_final.csv from the raw MoneyPuck files
│   ├── 02_eda.R          # summary statistics, distributions, group comparisons, correlations
│   ├── 03_modeling.R     # linear and mixed models, RMSE / adjusted R², cross-validation, robustness checks
│   └── 04_video_examples.R  # best/worst seasons through the model; mixed models with height in cm; shuffle test
└── slides/
    └── Poster_Slides.pdf # full poster: intro, wrangling, EDA, modeling, robustness, discussion
```

## Reproducing the analysis

1. Download the two MoneyPuck files into `data/` (see [`data/README.md`](data/README.md)).
2. From the repository root, run:

```bash
Rscript scripts/01_wrangling.R
Rscript scripts/02_eda.R
Rscript scripts/03_modeling.R
Rscript scripts/04_video_examples.R
```

Requires R with the `tidyverse` and `lme4` packages.

## Credits

- **Data:** all data comes from [MoneyPuck.com](https://moneypuck.com), created by Peter Tanner, which makes its NHL data free for non-commercial use. Thank you to MoneyPuck for making this kind of analysis possible.
- **Photos:** the title-slide photo in `slides/Poster_Slides.pdf` is by Scott Audette.
- This project started as a semester project for SDS 322E: Elements of Data Science at the University of Texas at Austin (Fall 2026).

## Author

**Ian Denning**: sports analytics, with a focus on hockey.
