# r/seed_sim_plot.R
# Exhibit 2, "Seed probability simulator" (Mostly Noise). SYNTHETIC data.
# Reads the dbt story mart, summarises how far packets stray from the claim
# at each packet size, and draws a funnel plot (Spiegelhalter, 2005).
# Run from the repo root: source("r/seed_sim_plot.R")

library(tidyverse)   # dplyr for summaries, ggplot2 for the chart
library(arrow)       # read_parquet()
source("r/theme_seeingthings.R")   # house style: theme_seeingthings() and the st colour tokens

CLAIM <- 0.8         # the packet's promise; must match P_GERMINATE in python/seed_sim.py
set.seed(2026)       # for the random sample of dots drawn on the chart

packets <- read_parquet("data/processed/seed_germination_packets.parquet")

# start snippet looking-glass
# ---- Checks: stop loudly if the data isn't what we expect ----
stopifnot(nrow(packets) == 12000)                          # 6 sizes x 2,000 packets
stopifnot(all(count(packets, packet_size)$n == 2000))      # 2,000 of each size

# ---- Summarise each packet size (like GROUP BY packet_size in SQL) ----
by_size <- packets |>
  group_by(packet_size) |>
  summarise(
    packets = n(),
    sim_sd  = sd(germination_rate),                # how far a typical packet strays
    lo95    = quantile(germination_rate, 0.025),   # middle 95% of simulated packets...
    hi95    = quantile(germination_rate, 0.975),   # ...falls between lo95 and hi95
    median  = median(germination_rate),
    .groups = "drop"
  ) |>
  mutate(theory_sd = sqrt(CLAIM * (1 - CLAIM) / packet_size))   # the square-root rule

# ---- The funnel: where 95% of honest packets should land, from the maths ----
# qbinom() gives exact binomial limits (seeds are whole numbers, so the edges step).
funnel <- tibble(packet_size = c(5, 10, 20, 50, 100, 500)) |>   # the sizes simulated
  mutate(
    lower = qbinom(0.025, packet_size, CLAIM) / packet_size,
    upper = qbinom(0.975, packet_size, CLAIM) / packet_size
  )
# end snippet looking-glass

# ---- 150 random packets per size, so the dots don't hide each other ----
dots <- packets |>
  group_by(packet_size) |>
  slice_sample(n = 150) |>
  ungroup()

# ---- Numbers quoted in the text, titles and alt text ----
small   <- by_size |> filter(packet_size == 5)
big     <- by_size |> filter(packet_size == 500)
share_6 <- mean(packets$germination_rate[packets$packet_size == 10] <= 0.6)

hero_title    <- "Small packets swing wildly; big ones keep their promise"
hero_subtitle <- sprintf(
    "Every packet was an honest 80%%. The middle 95%% of 5-seed packets landed<br>between %.0f%% and %.0f%%; for 500-seed packets, between %.0f%% and %.0f%%.",
  100 * small$lo95, 100 * small$hi95, 100 * big$lo95, 100 * big$hi95)

# ---- The chart, in layers (read top to bottom like a recipe) ----
seed_hero <- ggplot() +
  geom_ribbon(data = funnel, aes(x = packet_size, ymin = lower, ymax = upper),
              fill = "grey92", colour = st$grey, linewidth = 0.3) +        # the funnel: light fill, visible edges
  geom_hline(yintercept = CLAIM, linetype = "dashed", colour = st$ink) +   # the claim
  geom_jitter(data = dots, aes(x = packet_size, y = germination_rate),
              width = 0.03, height = 0.004, alpha = 0.25,
              colour = st$blue, size = 1) +                                # simulated packets (context)
  geom_linerange(data = by_size, aes(x = packet_size, ymin = lo95, ymax = hi95),
                 linewidth = 1.2, colour = st$vermillion) +                # middle 95% per size (3.87:1)
  annotate("text", x = 30, y = 0.83, label = "Claimed: 80%",
           hjust = 0.5, size = 3.5, colour = st$ink) +                      # in the gap between 20 and 50
  # key for the funnel: a small grey swatch, then dark text
  annotate("rect", xmin = 80, xmax = 92, ymin = 0.565, ymax = 0.635,
           fill = "grey92", colour = st$grey, linewidth = 0.3) +
  annotate("text", x = 100, y = 0.60, hjust = 0, size = 3.2, colour = st$ink,
           label = "Grey funnel: where 95% of\nhonest packets should land") +
  # key for the bars: a short vermillion bar, then dark text (vermillion text fails 4.5:1)
  annotate("segment", x = 86, xend = 86, y = 0.41, yend = 0.49,
           colour = st$vermillion, linewidth = 1.2) +
  annotate("text", x = 100, y = 0.45, hjust = 0, size = 3.2, colour = st$ink,
           label = "Orange bars: middle 95% of\nsimulated packets") +
  scale_x_log10(breaks = c(5, 10, 20, 50, 100, 500)) +
  scale_y_continuous(labels = scales::percent) +
  coord_cartesian(ylim = c(0, 1)) +                                        # zoom, don't drop dots jittered past 0% or 100%
  labs(title = hero_title, subtitle = hero_subtitle,
       x = "Seeds in the packet (log scale)", y = "Share of seeds that grew",
       caption = "Synthetic data: 2,000 simulated packets per size, 150 shown as dots.") +
  theme_seeingthings()

# ---- 4. Save a PNG for listing cards and LinkedIn previews ---------------------------------------------------------
ggsave("stories/images/seed-sim-hero.png", seed_hero, width = 8, height = 5, dpi = 200, bg = "white")

alt_text <- sprintf(
   "Funnel chart. Horizontal axis: seeds per packet, 5 to 500, on a log scale. Vertical axis: share of seeds that grew. A dashed line marks the packet's 80%% claim, and a grey funnel, wide on the left and narrow on the right, shows where 95%% of honest packets should land. Orange bars mark where the middle 95%% of simulated packets actually landed, and they match the funnel closely. Dots for simulated packets fill the funnel: the middle 95%% of 5-seed packets ranged from %.0f%% to %.0f%%, and of 500-seed packets from %.0f%% to %.0f%%.",
  100 * small$lo95, 100 * small$hi95, 100 * big$lo95, 100 * big$hi95)