# zplot version 2.1.0.9033
# Index contours and hachures
# Hachures are short lines that show the downhill direction. They are helpful
# when it is difficult to tell a crater from a hill by looking at the contours.
# We add them to some of the contours and leave the elevation data unchanged.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
p <- zplot(h, coords = list(y = y, x = x), contours = seq(100, 190, 5), index_contours = seq(100, 180, 20), contour_labels = TRUE, cmap = "forest", aspect = "equal")
fig <- zrelief(p, hachures = "down", every = 3, repeat_mm = 35)

zsave(fig, "e066.png", 124, 96, dpi = 225)
