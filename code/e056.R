# zplot version 2.1.0.9034
# East and north components
# Tidal currents change their direction and speed during each cycle. If we plot
# the northward against the eastward component, the simulated cycle forms an
# ellipse. Both axes must have the same scale, or the shape of the ellipse will
# be wrong.
library(zplot)
t <- seq(0, 2 * pi, length.out = 90)
fig <- zpolar(east = cos(t), north = .45 * sin(t + pi / 6), title = "Simulated tidal ellipse")

zsave(fig, "e056.png", 124, 96, dpi = 225)
