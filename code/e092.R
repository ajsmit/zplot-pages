# Threshold sensitivity in three dimensions
# Keep the camera and scale fixed. Compare the surfaces bounding concentrations of 0.2 and 0.6 in the simulated body.
library(zplot)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
f <- function(k) zvolume(v, u, u, u, type = "iso", level = k, lighting = TRUE, limits = c(0, 1), title = paste("Level", k))
fig <- zmosaic(f(.2), f(.6), ncol = 2)

zsave(fig, "e092.png", 168, 121, dpi = 165)
