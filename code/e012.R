# zplot version 2.1.0.9033
# Distance weighting
# Inverse distance weighting gives nearby stations more influence than distant
# ones, and the power controls how quickly the influence decreases. Compare a
# power of one with a power of four. Which map shows the individual stations
# more clearly?
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fit <- function(k) zgrid(x, y, z, gx, gx, "idw", power = k)
fig <- zfigure(fit(1), fit(4), ncol = 2, share = TRUE, assume_same_units = TRUE, title = "Simulated stations, powers 1 and 4")

zsave(fig, "e012.png", 124, 96, dpi = 225)
