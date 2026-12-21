# zplot version 2.1.0.9034
# Spatial observations at depth
# These simulated samples are spread through a block of sediment. Their colours
# show the distance from a sloping plane, which could represent a fault or the
# boundary between two layers. Depth increases downwards.
library(zplot)
library(zplot3d)
set.seed(71)
x <- matrix(runif(1800), ncol = 3)
d <- abs(x[, 3] - .5 * x[, 1] - .2) / sqrt(1.25)
fig <- zobjects(points = x, values = d, down = TRUE, label = "Distance")

zsave(fig, "e094.png", 124, 96, dpi = 225)
