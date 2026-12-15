# Mixing two sediment sources
# Connect mixtures of two end members in a ternary diagram. Check that all compositions sum to one.
library(zplot)
f <- seq(0, 1, .1)
a <- outer(f, c(.7, .2, .1)) + outer(1 - f, c(.1, .3, .6))
stopifnot(all(abs(rowSums(a) - 1) < 1e-9))
fig <- zternary(a, labels = c("Sand", "Silt", "Clay"), type = "line")

zsave(fig, "e078.png", 168, 121, dpi = 165)
