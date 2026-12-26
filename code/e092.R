# zplot version 2.1.0.9038
# Threshold sensitivity in three dimensions
# The size of an object can depend on our choice of threshold. We draw the same
# simulated body at concentrations of 0.2 and 0.6, with the same camera
# position. Which threshold would you choose, and how would you justify the
# choice?
library(zplot)
library(zplot3d)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
f <- function(k) zvolume(v, u, u, u, type = "iso", level = k, lighting = TRUE, limits = c(0, 1), title = paste("Level", k))
fig <- zlayout(f(.2), f(.6), ncol = 2)

zsave(fig, "e092.png", 124, 96, dpi = 225)
