# r/theme_seeingthings.R
# Seeing Things house style for ggplot2, v1 (3 Dec 2026).
# Colours come from docs/DESIGN_SYSTEM.md: change them there first, then here.
# Needs ggplot2 >= 4.0 (ink/paper) and ggtext (wrapping subtitles and captions).

library(ggplot2)

# Design tokens in one list, so no other script can overwrite them one by one
st <- list(
  ink        = "#222222",  # text and lines: near-black, softer than pure black
  paper      = "#FFFFFF",  # background
  grey       = "#6B6B6B",  # secondary text: 5.33:1 on white, passes WCAG AA
  grey_light = "#BDBDBD",  # context marks only, never the main message
  blue       = "#0072B2",  # chart highlight 1
  vermillion = "#D55E00",  # chart highlight 2
  green      = "#009E73"   # chart highlight 3
)

theme_seeingthings <- function(base_size = 13, base_family = "") {
  theme_minimal(                      # 1. a complete theme: sets EVERY element
    base_size   = base_size,          #    all text sizes scale from this one number
    base_family = base_family,        #    "" = default font for now
    ink   = st$ink,                   #    foreground colour for the whole plot
    paper = st$paper                  #    background colour
  ) +
    theme(                            # 2. a partial theme: changes ONLY what's listed
      plot.title.position   = "plot", #    title starts at the chart's left edge, not the axis
      plot.caption.position = "plot",
      plot.title    = element_text(face = "bold", size = rel(1.25),   # rel() = relative to base_size
                                   margin = margin(b = 4)),
      plot.subtitle = ggtext::element_textbox_simple(                 # wraps to the chart's width
                        colour = st$grey, margin = margin(b = 12)),
      plot.caption  = ggtext::element_textbox_simple(
                        colour = st$grey, size = base_size * 0.8,     # textbox needs a real size
                        margin = margin(t = 8)),
      axis.title    = element_text(colour = st$grey, size = rel(0.9)),
      axis.text     = element_text(colour = st$grey),
      panel.grid.minor = element_blank(),                 # minor lines add ink, not information
      panel.grid.major = element_line(linewidth = 0.4),   # visible on a phone; colour from ink/paper
      legend.position      = "top",                       # readers see the key before the data
      legend.justification = "left",
      plot.margin = margin(12, 16, 12, 12)                # top, right, bottom, left (in points)
    )
}