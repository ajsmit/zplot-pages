# zplot version 2.1.0.9009
# Inside the sampling boundary
# Linear interpolation within triangles gives estimates only inside the area
# enclosed by the stations, which is called the convex hull. The nearest station
# method fills the corners too. Are you willing to trust those corners?
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fig <- zfigure(zgrid(x, y, z, gx, gx, "triangle"), zgrid(x, y, z, gx, gx, "nearest"), ncol = 2, share = TRUE, assume_same_units = TRUE, title = "Triangulation and nearest stations")

zsave(fig, "e014.png", 124, 96, dpi = 225)
