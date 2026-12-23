# zplot version 2.1.0.9036
# Visibility from a lookout
# Which parts of the hill can you see from one position? We place an observer 2
# m above the ground and test the line of sight to every cell. The calculation
# uses only the elevations, so it ignores trees and buildings.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "viewshed", observer = c(300, 400, 2))

zsave(fig, "e065.png", 124, 96, dpi = 225)
