# Seeing Things design system (v1, 3 Dec 2026; updated 6 Dec 2026)

One set of tokens for the site (SCSS), R charts (`theme_seeingthings()`) and later Power BI.
Change a value here first, then in `assets/seeing-things.scss` and `r/theme_seeingthings.R`.

## Rules
1. At most 3 highlight colours in a chart; everything else grey.
2. Never colour alone: pair colour with a word, symbol or direct label.
3. Round the numbers shown on charts; exact values go in tables or the Looking Glass.
4. Small multiples beat one crowded chart.
5. The title states the finding, or asks the question the chart answers.
6. Long text wraps automatically: subtitles and captions use ggtext's textbox in the house theme (see Decisions).

## Colour tokens
Contrast is the WCAG ratio against white (#FFFFFF), or against the badge text where stated.
Text needs 4.5 or more; chart marks and other graphics need 3.0 or more.

| Token | Hex | Use | Contrast |
|---|---|---|---|
| ink | #222222 | Text, axes | 15.91 on white |
| paper | #FFFFFF | Background | |
| grey | #6B6B6B | Secondary text | 5.33 on white |
| grey-light | #BDBDBD | Context marks, Inconclusive badge | 1.88 on white: context only, never the main message |
| blue | #0072B2 | Chart highlight 1, links | 5.19 on white |
| vermillion | #D55E00 | Chart highlight 2 | 3.87 on white; never under text |
| green | #009E73 | Chart highlight 3 | 3.42 on white |


**See-through marks:** blue at 70% opacity blends to #4D9CC9 on white, 3.04:1, the lightest
it can go and still carry meaning (60% gives 2.55 and fails). Lighter is fine only for context marks.

## Verdict badges
Dark text (#222222) on the colour, always with the verdict word.

| Verdict | Hex | Text contrast |
|---|---|---|
| Causal | #009E73 | 4.65 |
| Confounded | #E69F00 | 7.06 |
| Coincidence | #56B4E9 | 6.89 |
| Reverse causation | #CC79A7 | 5.20 |
| Inconclusive | #BDBDBD | 8.47 |

## Wings
Neutral: wings are shown by name only (The Cabinet of Coincidences, Mostly Noise,
Decision Corridor, The Lab, The Engine Room). Colour is kept for verdict badges,
so a colour on the site always means a verdict. Will revisit in Phase 3 if wings need
more identity (an icon, not a colour).

## Fonts
- Headings: Anek Latin, 700 (inherits the body font; normal width) (SIL OFL)
- Body: Anek Latin, 400 (passed reading test on the live site, 6 Dec 2026)
- Badges: Anek Latin, 600
- Weights loaded: 400, 600, 700 (one Google Fonts request)
- Hosting: Google Fonts for now (mentioned in the privacy note on About); self-host later to avoid sending visitor IPs to Google.

## Decisions
- **Wrapping:** ggtext `element_textbox_simple()` for subtitles and captions in the house theme,
  so every chart wraps to its own width automatically (decided 3 Dec 2026). Labels are read as
  Markdown: use `<br>` for a line break, and avoid stray `*` and `_`. Titles stay short instead (rule 5).
- **base_size:** 13. Readable on a phone once the browser shrinks the chart; wrapping handles the width.
- **Gridlines:** `linewidth = 0.4` as the starting point (0.3 was too faint on both hero charts).
  Confirm on a phone at arm's length: keep the lightest width that's still visible.

## Inspiration
Five charts studied 1–2 Dec 2026. Each note asks: does the title state the finding,
what makes it readable, and what to steal.

1. **"Epstein Files Transparency Act"** (r/dataisbeautiful)
   - Title states the finding? Yes: "Passed", bold and clear.
   - Readable because: high-contrast colours; bold labels and cards show everything at a glance.
   - Steal: two or three strongly contrasting colours for the categories; understandable in one glance.

2. **"Impact of vibe-coding on fonts"** (r/dataisbeautiful)
   - Title states the finding? No, it names the topic; the finding (font use changed sharply over time) comes from reading the chart.
   - Readable because: a ranked callout that updates over time, linked to a line chart of the trend underneath.
   - Steal: callouts limited to three data points in three colours. (Animation parked for Phase 3+; it needs a still fallback.)

3. **"Life in the 6 biggest economies"** (r/dataisbeautiful)
   - Title states the finding? No; the finding (Japan scores best on these measures) comes from reading.
   - Readable because: a heatmap makes highs and lows stand out, and symbols mark the best in each category.
   - Steal: simple layout, rounded numbers, symbols alongside colour (the "never colour alone" rule). Heatmap idea for Exhibit 3.

4. **"Which way does the metro run?"** (r/dataisbeautiful)
   - Title states the finding? It asks a question, which suits Double Take: question first, chart answers.
   - Readable because: small multiples (one compass per city), weighted by line length and coloured by line.
   - Steal: small multiples instead of one crowded chart.
   - Lesson: I first read it as showing usage, but it's weighted by length. Read what a chart measures before reading its story.

5. **"The Plastics Crisis"** (Information is Beautiful, David McCandless)
   - Title states the finding? Mostly topic titles; the findings sit in annotations.
   - Readable because: a different chart type for each question (Sankey flow, table, 100% bar, dot grid, metro map, bubbles); status shown as coloured pills with words.
   - Steal: coloured pill plus word for verdict badges; the Sankey as the reference for Exhibit 9; "?" symbols to show uncertainty honestly.
   - Critique: "size = impact" and "thickness = impact" are never defined, so judgement is drawn as if it were data; images have no alt text; one striking figure (93% of microplastics from tyres) didn't match the IUCN source (Boucher and Friot, 2017).