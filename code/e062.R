# Direction of descent
# Use a cyclic palette for aspect so adjacent bearings around north have similar colours.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "aspect")
fig$palette <- hcl(h = seq(0, 360, length.out = 256), c = 55, l = 65)

zsave(fig, "e062.png", 168, 121, dpi = 165)
