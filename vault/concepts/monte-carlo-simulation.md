---
type: technique
wing: "Mostly Noise"
status: seed
summary: "Answer 'how likely is this by chance?' by simulating it thousands of times with a fixed seed."
---

# Monte Carlo simulation

**In one line:** when the maths is hard or you want to see it, make the computer play out the random process thousands of times and look at the spread of results.

## Why it matters
It turns probability into something you can count and plot. The bootstrap in Exhibit 1 is a close cousin: it resamples real data instead of simulating new data.

## Leads to
- [[law-of-large-numbers]]

## Seen in exhibits
- [[exhibit-02-seed-simulator]]