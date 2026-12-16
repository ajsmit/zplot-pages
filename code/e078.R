# zplot version 2.1.0.9009
# Mixing two sediment sources
# Suppose that the sediment in an estuary is a mixture from two sources. Each
# mixture consists of sand, silt and clay, and all the possible mixtures lie on
# a straight line between the sources. The code confirms that the three
# fractions add up to one.
library(zplot)
f <- seq(0, 1, .1)
a <- outer(f, c(.7, .2, .1)) + outer(1 - f, c(.1, .3, .6))
stopifnot(all(abs(rowSums(a) - 1) < 1e-9))
fig <- zternary(a, labels = c("Sand", "Silt", "Clay"), type = "line")

zsave(fig, "e078.png", 124, 96, dpi = 225)
