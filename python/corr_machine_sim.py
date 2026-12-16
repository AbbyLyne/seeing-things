# python/corr_machine_sim.py
# Exhibit 3, "The Correlation Machine" (The Cabinet of Coincidences): the noise half.
#
# What it does: makes 200 series of pure chance, correlates every pair of them,
# and saves one row per pair. If the machine still "finds" strong correlations
# here, they can only be coincidences, because nothing is related to anything.
#
# SYNTHETIC DATA. Nothing here is real; that's the point.
# Run from the repo root:  uv run python python/corr_machine_sim.py

from pathlib import Path

import numpy as np
import pandas as pd

# ---- Settings (change these, not the code below) ---------------------------
SEED = 2026         # fixed seed: the same "random" numbers every run, so page numbers never drift
N_SERIES = 200      # how many unrelated series the machine scans
N_YEARS = 30        # length of each series, like 30 years of annual data
OUT_DIR = Path("data/raw/sim")   # same folder as Exhibit 2's raw file; Path() works on Windows and Mac

rng = np.random.default_rng(SEED)

# ---- 1. Make the series ----------------------------------------------------
# Rows are series, columns are years: a 200 x 30 grid of numbers.
#
# White noise: every year is a fresh draw, unrelated to the year before
# (like rolling a die each year).
white_noise = rng.normal(loc=0, scale=1, size=(N_SERIES, N_YEARS))

# Random walk: each year = last year + a fresh draw, so the series drifts
# and looks like a trend (like a share price or a population count).
# cumsum(axis=1) = a running total along each ROW, i.e. across the years.
# (axis=0 would run down the columns, mixing different series together.)
steps = rng.normal(loc=0, scale=1, size=(N_SERIES, N_YEARS))   # new draws, so the walks share nothing with the noise
random_walk = steps.cumsum(axis=1)


# ---- 2. Correlate every pair -----------------------------------------------
def all_pairs(values, kind):
    """Pearson r for every pair of rows in `values`, one row per pair."""
    # np.corrcoef treats each ROW as a variable, so this is a 200 x 200 grid:
    # cell [i, j] = correlation between series i and series j.
    r_grid = np.corrcoef(values)

    # The grid holds every pair twice ([3, 7] and [7, 3]) plus the diagonal
    # (each series with itself, always 1). triu_indices with k=1 gives the
    # positions strictly ABOVE the diagonal: each pair once, no self-pairs.
    a, b = np.triu_indices(N_SERIES, k=1)

    return pd.DataFrame({
        "kind": kind,
        "series_a": a + 1,        # +1 so series are numbered 1-200, not Python's 0-199
        "series_b": b + 1,
        "n_years": N_YEARS,
        "r": r_grid[a, b],        # pick those cells out of the grid
    })


# Stack the two kinds into one table (SQL: UNION ALL)
pairs = pd.concat(
    [all_pairs(white_noise, "white_noise"), all_pairs(random_walk, "random_walk")],
    ignore_index=True,            # renumber rows 0..n instead of repeating each piece's numbering
)

# ---- 3. Check before saving (stop loudly if anything is off) ---------------
expected_per_kind = N_SERIES * (N_SERIES - 1) // 2    # "200 choose 2"; // keeps it a whole number
assert len(pairs) == 2 * expected_per_kind, "wrong number of pairs"
assert pairs["r"].between(-1, 1).all(), "a correlation outside -1 to 1"
assert (pairs["series_a"] < pairs["series_b"]).all(), "a pair listed backwards or with itself"
assert not pairs.duplicated(["kind", "series_a", "series_b"]).any(), "a duplicated pair"

# ---- 4. Save ---------------------------------------------------------------
OUT_DIR.mkdir(parents=True, exist_ok=True)
out_file = OUT_DIR / "corr_machine_pairs.parquet"
pairs.to_parquet(out_file, index=False)

# ---- 5. A way to see the data ------------------------------------------------
print(f"Saved {len(pairs):,} pairs to {out_file}")
print(f"Pairs per kind: {expected_per_kind:,}\n")

print("First 5 rows:")
print(pairs.head(), "\n")

# How strong are chance correlations? |r| = strength, ignoring direction.
pairs["abs_r"] = pairs["r"].abs()
print("Strength of chance correlations (|r|) by kind:")
print(pairs.groupby("kind")["abs_r"].describe().round(3), "\n")

print("Share of pairs with |r| above 0.5 (people often call that 'strong'):")
print(pairs.groupby("kind")["abs_r"].apply(lambda x: (x > 0.5).mean()).round(3), "\n")

print("The machine's 5 'best discoveries' among the white noise:")
print(
    pairs[pairs["kind"] == "white_noise"]
    .sort_values("abs_r", ascending=False)
    .head(5)
    .round(3)
)