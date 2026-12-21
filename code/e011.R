# zplot version 2.1.0.9034
# Nearest station domains
# The simplest way to fill a map from scattered stations is to give every
# location the value of its nearest station. The white points show the stations.
# Look for large areas that depend on a single observation, because the
# estimates are least certain there.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fig <- zgrid(x, y, z, gx, gx, "nearest") |> zmark(x, y, "points", colour = "white")

zsave(fig, "e011.png", 124, 96, dpi = 225)
