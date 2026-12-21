# zplot version 2.1.0.9033
# Two views of one relief model
# Part of a three-dimensional surface is always hidden from view. We draw the
# hill from two opposite directions and keep the vertical scale the same. What
# can you see in one panel that is hidden in the other?
library(zplot)
library(zplot3d)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
scene <- zsurface(h, x, y, wire = TRUE, label = "Elevation (m)")
fig <- zlayout(zcamera(scene, azimuth = 45, exaggeration = 2), zcamera(scene, azimuth = 225, exaggeration = 2), ncol = 2)

zsave(fig, "e068.png", 124, 96, dpi = 225)
