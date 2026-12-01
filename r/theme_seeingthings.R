# r/theme_seeingthings.R
# Seeing Things house style for ggplot2, v0 (1 Dec 2026).
# Colours and fonts are PLACEHOLDERS until docs/DESIGN_SYSTEM.md (Thu 3 Dec).
# Needs ggplot2 >= 4.0 (for ink/paper)

library(ggplot2)

# Placeholder colours, kept as named objects so chnages can be made easily and in one place
st_ink   <- "#222222"    # text and lines: near-black as it's slightly softer than pure black
st_paper <- "#FFFFFF"    # background
st_grey  <- "#6B6B6B"    # secondary text: about 5:1 contrast on white, passes WCAG AA

theme_seeingthings <- function(base_size = 13, base_family ="") {
  theme_minimal(                    # 1. a complete theme: sets EVERY element 
    base_size = base_size,          #    all text sizes scale from this one number
    base_family = base_family,      #    "" = default front for now
    ink = st_ink,                   #    foreground colour for the whole plot
    paper = st_paper                #    background colour
    ) +
    theme(                            # 2. a partial theme: chnages ONLY whats listed 
      plot.title.position   = "plot", #  title starts at the chart's left edge not the axis
      plot.caption.position = "plot", 
      plot.title    = element_text(face = "bold", size = rel(1.25),  # rel() = relative to base_size
                                 margin = margin(b = 4)),
      plot.subtitle = element_text(colour = st_grey, margin = margin(b = 12)),
      plot.caption  = element_text(colour = st_grey, size = rel(0.8), hjust = 0),
      axis.title    = element_text(colour = st_grey, size = rel(0.9)),
      axis.text     = element_text(colour = st_grey),
      panel.grid.minor = element_blank(),                 # minor lines add ink, not information
      panel.grid.major = element_line(linewidth = 0.3),   # thinner; colour still comes from ink/paper
      legend.position      = "top",                       # readers see the key before the data, can change later
      legend.justification = "left",
      plot.margin = margin(12, 16, 12, 12)                # top, right, bottom, left (in points) 
        )
}