# zplot version 2.1.0.9037
# Range within survey blocks
# How variable are the measurements inside each survey block? We subtract the
# minimum from the maximum in every block. Be careful with blocks that have only
# one observation, because their range is always zero.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
b <- seq(0, 1, .25)
f <- function(stat) zreduce(x, y, z, b, b, stat)$z
fig <- zplot(f("max") - f("min")) |> zlabels(label = "Within-bin range")

zsave(fig, "e017.png", 124, 96, dpi = 225)
