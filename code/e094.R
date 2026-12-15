# Spatial observations at depth
# Colour simulated samples by their distance from a dipping plane. Depth increases downwards.
library(zplot)
set.seed(71)
x <- matrix(runif(1800), ncol = 3)
d <- abs(x[, 3] - .5 * x[, 1] - .2) / sqrt(1.25)
fig <- zobjects(points = x, values = d, down = TRUE, label = "Distance")

zsave(fig, "e094.png", 168, 121, dpi = 165)
