# Index contours and hachures
# Add short downhill ticks along selected contours. Retain the unmodified elevation matrix for later analysis.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
p <- zplot(h, coords = list(y = y, x = x), contours = seq(100, 190, 5), index_contours = seq(100, 180, 20), contour_labels = TRUE, cmap = "forest", aspect = "equal")
fig <- zrelief(p, hachures = "down", every = 3, repeat_mm = 35)

zsave(fig, "e066.png", 168, 121, dpi = 165)
