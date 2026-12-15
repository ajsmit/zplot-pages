# Visibility from a lookout
# Place the observer two metres above a selected grid cell. The visibility calculation uses only the elevation surface.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "viewshed", observer = c(300, 400, 2))

zsave(fig, "e065.png", 168, 121, dpi = 165)
