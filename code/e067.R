# zplot version 2.1.0.9034
# A surface coloured by slope
# Here the height of the surface shows the elevation, and its colour shows the
# slope. We double the vertical scale to make the shape easier to see. Remember
# to mention this in the caption, because the hill looks steeper than it is.
library(zplot)
library(zplot3d)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
s <- zterrain(a, "slope")
fig <- zcamera(zsurface(h, x, y, values = s$z, label = "Slope (degrees)"), exaggeration = 2)

zsave(fig, "e067.png", 124, 96, dpi = 225)
