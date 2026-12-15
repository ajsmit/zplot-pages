# Occupancy and sampling effort
# Empty bins and bins with one measurement have different precision. Place counts beside the means.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
b <- seq(0, 1, .2)
fig <- zfigure(zreduce(x, y, z, b, b, label = "Mean"), zreduce(x, y, z, b, b, "count", label = "Count"), ncol = 2)

zsave(fig, "e016.png", 168, 121, dpi = 165)
