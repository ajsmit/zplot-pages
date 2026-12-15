# East and north components
# Keep equal units along the two axes of a tidal ellipse. One cycle uses a phase lag between the two current components.
library(zplot)
t <- seq(0, 2 * pi, length.out = 90)
fig <- zphase(cos(t), .45 * sin(t + pi / 6), title = "Simulated tidal ellipse")

zsave(fig, "e056.png", 168, 121, dpi = 165)
