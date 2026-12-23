# zplot version 2.1.0.9035
# Occupancy and sampling effort
# A mean of one observation and a mean of eight look the same on a map, although
# they differ greatly in precision. We place the number of observations in each
# bin beside the means, so that the sampling effort is visible as well.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
b <- seq(0, 1, .2)
fig <- zfigure(zreduce(x, y, z, b, b) |> zlabels(label = "Mean"), zreduce(x, y, z, b, b, "count") |>
  zlabels(label = "Count"), ncol = 2)

zsave(fig, "e016.png", 124, 96, dpi = 225)
