# zplot version 2.1.0.9035
# Concentration of samples
# When many points overlap, we can count them in bins. Here we compare
# rectangles with hexagons for the same simulated observations. The number of
# observations is identical, so any difference in the pattern comes from the
# shape and position of the bins.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
u <- x + y
v <- x - y
fig <- zfigure(zreduce(u, v, bins = 12, hex = FALSE), zreduce(u, v, bins = 12, hex = TRUE), ncol = 2, title = "Rectangular and hexagonal bins")

zsave(fig, "e018.png", 124, 96, dpi = 225)
