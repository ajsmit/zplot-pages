# Inside the sampling boundary
# Linear interpolation within triangles leaves unsampled corners outside the convex hull. Compare those corners with nearest station estimates.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fig <- zfigure(zgrid(x, y, z, gx, gx, "triangle"), zgrid(x, y, z, gx, gx, "nearest"), ncol = 2, share = TRUE, assume_same_units = TRUE, title = "Triangulation and nearest stations")

zsave(fig, "e014.png", 168, 121, dpi = 165)
