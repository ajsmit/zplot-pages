# Concentration of samples
# Compare rectangular and hexagonal counts for simulated measurements with the same sample size.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
u <- x + y
v <- x - y
fig <- zfigure(zbins(u, v, bins = 12, hex = FALSE), zbins(u, v, bins = 12, hex = TRUE), ncol = 2, title = "Rectangular and hexagonal bins")

zsave(fig, "e018.png", 168, 121, dpi = 165)
