# Two views of one relief model
# Change only the camera azimuth to compare opposite flanks. Keep the same vertical exaggeration for both views.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
scene <- zsurface(h, x, y, wire = TRUE, label = "Elevation (m)")
fig <- zmosaic(zcamera(scene, azimuth = 45, exaggeration = 2), zcamera(scene, azimuth = 225, exaggeration = 2), ncol = 2)

zsave(fig, "e068.png", 168, 121, dpi = 165)
