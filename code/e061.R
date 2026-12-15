# Steep slopes on Maunga Whau
# Reverse the stored rows to place north at the top. Use metre coordinates before calculating slope angles.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "slope")

zsave(fig, "e061.png", 168, 121, dpi = 165)
