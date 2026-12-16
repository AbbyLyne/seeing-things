# r/corr_machine_plot.R
# Exhibit 3 hero chart: p-value histograms for the two kinds of noise.
# Needs `pairs` and `discoveries` from r/corr_machine_model.R (run that first).

library(ggplot2)
source("r/theme_seeingthings.R")   # same line as the other plot scripts

# If nothing is related, p-values are spread evenly from 0 to 1 (a "uniform" distribution),
# so each of 20 bins 0.05 wide should hold about 1/20 of the pairs: the dashed line.
pairs_per_kind <- discoveries$pairs_tested[1]
flat_line      <- pairs_per_kind / 20

# Friendlier facet labels than the raw kind codes
pairs$kind_label <- factor(
  pairs$kind,
  levels = c("white_noise", "random_walk"),
  labels = c("White noise: a fresh draw each year", "Random walks: each year builds on the last")
)

# Numbers for the title come from code, never typed
n_noise_hits <- discoveries$raw_p_lt_05[discoveries$kind == "white_noise"]

corr_hero <- ggplot(pairs, aes(x = p_value)) +
  geom_histogram(
    breaks = seq(0, 1, by = 0.05),          # 20 bins; the first bin is exactly "p < 0.05"
    fill = st$blue, colour = "white"
  ) +
  geom_hline(yintercept = flat_line, linetype = "dashed") +
  facet_wrap(~ kind_label, ncol = 1) +      # stacked: reads better on a phone; same y scale so the panels compare honestly
  scale_y_continuous(labels = scales::label_comma()) +   # 9,000 not 9000
  labs(
    title = sprintf("Pure noise still produced %s 'significant' correlations", format(n_noise_hits, big.mark = ",")),
    subtitle = stringr::str_wrap(sprintf(            # str_wrap: the Week 5 fix for cut-off subtitles
      "p-values for %s pairs of unrelated series per panel. Dashed line: what chance alone looks like",
      format(pairs_per_kind, big.mark = ",")
    ), width = 70),
    x = "p-value (left of 0.05 = what a naive scan calls a discovery)",
    y = "Pairs",
    caption = "Synthetic data: 200 series x 30 years, seed 2026"
  ) +
  theme_seeingthings()

corr_hero