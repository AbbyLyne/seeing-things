# r/f1_pole_plot.R
# Exhibit 1 hero chart: median finishing position for each grid slot,
# with the middle half of finishes, against a "finish where you start" line.
# Run r/f1_pole_model.R first: this script uses f1, m_grid and m_team that are generated from it.

library(tidyverse)
source("r/theme_seeingthings.R")   # house style: theme_seeingthings() and the st colour tokens

 # ---- 1. Summarise each grid slot (SQL's GROUP BY, in dplyr) ---------------------------------------------------------
by_grid <- f1 |>
  group_by(grid) |>
  summarise(
    starts        = n(),                                  # how many finishes from this slot
    median_finish = median(finish_position),              # the typical finishing position
    q25           = quantile(finish_position, 0.25),      # 25th percentile: better finishes
    q75           = quantile(finish_position, 0.75),      # 75th percentile: worse finishes
    .groups = "drop"                                      # return an ordinary table, not a grouped one
  )
by_grid                                                   # check: 20 rows, one per grid slot, and starts in the 70s–80s each

# ---- 2. Numbers for the title, computed here so they're never typed ---------------------------------------------------------
rho      <- cor(f1$grid, f1$finish_position, method = "spearman")
drop_pct <- (coef(m_grid)["grid"] - coef(m_team)["grid"])/ coef(m_grid)["grid"] *100

hero_title    <- "Start further back, finish further back"
hero_subtitle <- sprintf(
   "Grid and finishing order agree strongly (rank correlation %.2f).<br>Comparing team-mates in the same car, grid's effect is %.0f%% smaller: much of it is the car.",
  rho, drop_pct)

# ---- 3. The chart, one layer at a time ---------------------------------------------------------
diagonal <- tibble(grid = c(1,20), finish = c(1,20))      # the "finish where you start" line

f1_hero <- ggplot(by_grid, aes(x = grid)) +
  # reference line: drawn from data points, so it stays correct with the reversed axis
  geom_line(data = diagonal, aes(y = finish),
            linetype = "dashed", colour = st$grey, linewidth = 0.5) +
  annotate("text", x = 18.8, y = 19.9, label = "Finish where you start",
           colour = st$grey, size = 3.5, hjust = 1) +
  # middle half of finishes for each slot: 70% blue = 3.04:1 on white, the lightest that still passes
  geom_linerange(aes(ymin = q25, ymax = q75),
                 colour = st$blue, alpha = 0.7, linewidth = 1.6) +
  # the typical finish for each slot: solid blue with a white ring, so it stands out from its bar
  geom_point(aes(y = median_finish), shape = 21, fill = st$blue,
             colour = "white", stroke = 0.8, size = 2.8) +
  scale_x_continuous(breaks = c(1, 5, 10, 15, 20)) +
  scale_y_reverse(breaks = c(1, 5, 10, 15, 20)) +         # 1st at the top
  labs(
    title    = hero_title,
    subtitle = hero_subtitle,
    x        = "Start grid position",
    y        = "Finishing position",
    caption  = sprintf(
      "Dots: median finish. Bars: middle half of finishes (25th to 75th percentile).<br>%s classified finishes, 2022–2025. Data: Jolpica F1 API, CC BY-NC-SA 4.0.",
      format(nrow(f1), big.mark = ","))
  ) +
  theme_seeingthings()

f1_hero                                                   # draws it in the Plots pane

# ---- 4. Save a PNG for listing cards and LinkedIn previews ---------------------------------------------------------
ggsave("stories/images/f1-pole-hero.png", f1_hero, width = 8, height = 5, dpi = 200, bg = "white")
