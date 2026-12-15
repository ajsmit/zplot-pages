# A surface coloured by slope
# Use measured elevations for the geometry and calculated slope for colour. Exaggerate the vertical dimension by a factor of two.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
s <- zterrain(a, "slope")
fig <- zcamera(zsurface(h, x, y, values = s$z, label = "Slope (degrees)"), exaggeration = 2)

zsave(fig, "e067.png", 168, 121, dpi = 165)
