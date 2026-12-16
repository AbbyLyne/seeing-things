---
type: exhibit
wing: "The Cabinet of Coincidences"
status: seed
summary: "Scan enough unrelated series and chance alone hands you 'discoveries'."
---

# Exhibit 3: The Correlation Machine

Synthetic data: 200 series × 30 years, seed 2026, made by `python/corr_machine_sim.py`.
The noise half was built 16 Dec 2026. Real NZ series come in January.

## Double Take (written 16 Dec 2026, before seeing any results)

1. The machine correlates every pair of 200 pure-noise series (19,900 pairs).
   How many come out "significant" at p < 0.05?
   - My guess: about 995 (19,900 ÷ 20)
   - Why I guessed that: every null hypothesis here is true, and a test at
     p < 0.05 rejects a true null 1 time in 20 by luck alone. So about 5% of
     the pairs should look "significant" even though none are related.
2. Random walks (each year = last year + a random step): more, fewer or about
   the same "significant" pairs than white noise?
   - My guess: fewer, or about the same
   - Why I guessed that: random walks have some structure, but they're still
     random, so I don't think unrelated walks will produce significant
     correlations any more often than white noise does.

## Check figures (fill in after running r/corr_machine_model.R)

| What | White noise | Random walks |
|---|---|---|
| Pairs tested | 19,900 | 19,900 |
| p < 0.05, no correction | 984 | 11,130 |
| Share p < 0.05 | 4.9% | 55.9% |
| Still "significant" after Bonferroni | 0 | 2,776 |
| Still "significant" after BH (FDR) | 0 | 10,036 |
| Strongest r found | 0.683 | 0.974 |

- dbt build: PASS=34, 28 data tests, ERROR=0
- Where my guesses landed: Guess 1 close (995 vs 984). Guess 2 wrong: random
  walks gave about 11x more "significant" pairs, and corrections didn't fix it.
- Float check: no hits (only the warning comment in the new model)

## Links

- Technique: [[correlation]]
- Brain trap: [[apophenia]]
- Leads to: [[spurious-correlation]]
- Echo candidate: [[exhibit-02-seed-simulator]] (chance alone, again)
- Related: [[monte-carlo-simulation]]