# zplot version 2.1.0.9038
# A curved satellite swath
# The cells in a satellite image are seldom neat rectangles of longitude and
# latitude. Here we provide the positions of the four corners of every simulated
# cell, and zplot uses them to draw each cell with its true shape.
library(zplot)
i <- 0:16
j <- 0:20
lon <- outer(i, j, function(i, j) 12 + .3 * j + .1 * i)
lat <- outer(i, j, function(i, j) -37 + .3 * i + .15 * sin(j / 4))
centre <- function(x) (x[-1, -1] + x[-1, -ncol(x)] + x[-nrow(x), -1] + x[-nrow(x), -ncol(x)]) / 4
fig <- zmesh(sin(centre(lon)) + cos(centre(lat)), lon, lat, projection = "mercator", coast = FALSE) |>
  zlabels(label = "Simulated signal")

zsave(fig, "e090.png", 124, 96, dpi = 225)
