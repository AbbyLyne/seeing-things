# r/corr_machine_model.R
# Exhibit 3, "The Correlation Machine": turn every pair's t statistic into a
# p-value, then correct for having run 19,900 tests per kind.
# Reads the story mart dbt wrote. Run from the repo root (getwd() ends in seeing-things).

library(arrow)
library(dplyr)

pairs <- read_parquet("data/processed/corr_machine_pairs.parquet")
glimpse(pairs)   # the column names you see are the truth

# ---- 1. p-values -------------------------------------------------------------
# p = the chance of an r at least this far from 0 IF the two series were unrelated.
# pt() is the t-distribution's "share below this value". pt(-abs(t)) is one tail;
# doubled, it counts both directions (a strong negative r surprises us as much as a positive one).
# df = n - 2: two points are "used up" fitting a line, so 30 years leaves 28.
pairs <- pairs |>
  mutate(p_value = 2 * pt(-abs(t_stat), df = n_years - 2))

# Check 1: the formula. On two made-up series, our route (r -> t -> p) must give
# exactly the p-value R's own cor.test() gives.
set.seed(2026)
x <- rnorm(30); y <- rnorm(30)
r_xy <- cor(x, y)
t_xy <- r_xy * sqrt((30 - 2) / (1 - r_xy^2))
stopifnot(abs(2 * pt(-abs(t_xy), df = 28) - cor.test(x, y)$p.value) < 1e-12)

# Check 2: the SQL. Rebuild t from r in R; it must match the mart's t_stat.
stopifnot(all(abs(pairs$t_stat - pairs$r * sqrt((pairs$n_years - 2) / (1 - pairs$r^2))) < 1e-9))

# ---- 2. Corrections for running many tests ------------------------------------
# group_by(kind): each kind is its own family of 19,900 tests, corrected separately.
# Bonferroni: multiply each p by the number of tests (capped at 1). Controls the chance
#   of even ONE false alarm across the whole family. Strict.
# BH (Benjamini-Hochberg): controls the expected SHARE of false alarms among the
#   pairs you call "discoveries". Less strict, so it keeps more real findings when there are some.
pairs <- pairs |>
  group_by(kind) |>
  mutate(
    p_bonferroni = p.adjust(p_value, method = "bonferroni"),
    p_bh         = p.adjust(p_value, method = "BH")
  ) |>
  ungroup()

# ---- 3. How many "discoveries" at the usual 0.05 line? -----------------------
discoveries <- pairs |>
  group_by(kind) |>
  summarise(
    pairs_tested   = n(),
    raw_p_lt_05    = sum(p_value < 0.05),        # what a naive scan reports
    share_raw      = mean(p_value < 0.05),       # mean() of TRUE/FALSE = share TRUE
    bonferroni     = sum(p_bonferroni < 0.05),
    fdr_bh         = sum(p_bh < 0.05),
    .groups = "drop"
  )
print(discoveries)

# Expectation for pure noise: about 5% of tests come in under 0.05 by luck alone.
# Not a stopifnot: pairs share series, so the share can drift a little from 5%.
noise_share <- discoveries$share_raw[discoveries$kind == "white_noise"]
cat(sprintf("\nWhite noise: %.1f%% of pairs 'significant' (expect about 5%%)\n", 100 * noise_share))