# Changing the illumination
# Compare shaded relief for opposite azimuths. Apparent depth changes even though the elevations remain fixed.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
f <- function(az) zterrain(a, "relief", azimuth = az, altitude = 35)
fig <- zfigure(f(315), f(135), ncol = 2, title = "North-west and south-east illumination")

zsave(fig, "e063.png", 168, 121, dpi = 165)
