---
type: exhibit
wing: "Mostly Noise"
status: seed
summary: "Honest seed packets swing wildly when they're small; the spread shrinks with the square root of packet size."
---

# Exhibit 2: Seed probability simulator

**In one line:** a disappointing small packet is usually just noise.

## Double Take (written 29 Nov 2026, before seeing any results)
- Question: plant 10 seeds from an honest 80% packet. How often will 6 or fewer grow?
- First guess: 78% (I misread it as "6 or more"; corrected before running anything)
- Corrected guess: 15%
- Why: in this simple model, with no other conditions, most packets should land near 8 of 10.
  With real-world factors (shelf life, temperature, how I grow them) I'd expect 20–30%.
- Lesson: my guesses changed with how I read the question. "By pure chance" and "in real life" are different questions with different answers.

## Check figures (fill in after running r/seed_sim_plot.R)
- Packets: 12,000 (6 sizes × 2,000)
- 10-seed packets with 6 or fewer: 11.7% (234 of 2,000); with 6 or more: 96.6%
- Middle 95%, 5-seed packets: 40% to 100%
- Middle 95%, 500-seed packets: 76.4% to 83.4%

## Links
- Concept: [[law-of-large-numbers]]
- Technique: [[monte-carlo-simulation]]
- Bias: [[law-of-small-numbers]]
- Echo: small schools in league tables (Wainer, 2007), no page yet