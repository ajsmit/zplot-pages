# Range within survey blocks
# Subtract the minimum from the maximum inside each occupied bin. Single observations give a range of zero.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
b <- seq(0, 1, .25)
f <- function(stat) zreduce(x, y, z, b, b, stat)$z
fig <- zplot(f("max") - f("min"), label = "Within-bin range")

zsave(fig, "e017.png", 168, 121, dpi = 165)
