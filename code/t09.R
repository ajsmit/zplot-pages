# Where should a contour go?
library(zplot)

# Choose a reference surface
ridge <- function(y, x) exp(-((x - .5 * y)^2) / 2) * cos(y / 2)
x <- seq(-4, 4, 1)
u <- seq(-4, 4, .125)
p <- zplot(outer(x, x, ridge),
  coords = list(y = x, x = x), units = "1",
  contours = c(-.2, .2, .6), limits = c(-1, 1), cmap = "anomaly"
)

# Compare at common coordinates
fine <- zregrid(p, x = u, y = u, method = "bilinear")
truth <- outer(u, u, ridge)
q <- zplot(truth,
  coords = list(y = u, x = u), units = "1", limits = c(-1, 1),
  contours = c(-.2, .2, .6), cmap = "anomaly"
)
fig <- zfigure(fine, q, ncol = 2, share = TRUE, font = 9, title = "Interpolation and known surface")

zsave(fig, "t09.png", 176, 115, dpi = 180)

# Verify that interpolation reproduces the values at the original positions. Calculate the largest absolute error across the finer grid.
i <- match(x, u)
stopifnot(max(abs(fine$z[i, i] - p$z)) < 1e-9)
print(max(abs(fine$z - truth)))
