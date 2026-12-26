# zplot version 2.1.0.9037
# Steep slopes on Maunga Whau
# To calculate a slope, we need horizontal distances and elevations in the same
# unit. Both are in metres here. We reverse the columns of volcano to place west
# on the left of the map, as in Lesson 1.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "slope")

zsave(fig, "e061.png", 124, 96, dpi = 225)
