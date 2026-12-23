# zplot version 2.1.0.9035
# Strikes and dips
# Geologists describe a tilted layer of rock with two angles. The strike is the
# direction of a horizontal line on the layer, and the dip is the angle at which
# the layer slopes down. The numbers beside these three simulated measurements
# give the dip.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zsymbol(a, c(120, 310, 480), c(230, 500, 620), "bedding", size_mm = 6, strike = c(30, 75, 120), dip = c(15, 30, 55), colour = "white")

zsave(fig, "e069.png", 124, 96, dpi = 225)
