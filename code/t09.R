# zplot version 2.1.0.9019
# How interpolation affects contours
library(zplot)

# Choose a surface that we know
# The height of the ridge at any position
ridge <- function(y, x) exp(-((x - .5 * y)^2) / 2) * cos(y / 2)
# The survey grid, then the finer grid
x <- seq(-4, 4, 1)
u <- seq(-4, 4, .125)
# Sample the ridge at the survey positions
p <- zplot(outer(x, x, ridge),
  coords = list(y = x, x = x), units = "1",
  contours = c(-.2, .2, .6), limits = c(-1, 1), cmap = "anomaly"
)

# Compare the surfaces at the same positions
# Estimate the height on the finer grid
fine <- zregrid(p, x = u, y = u, method = "bilinear")
# Calculate the true height at the same positions
truth <- outer(u, u, ridge)
q <- zplot(truth,
  coords = list(y = u, x = u), units = "1", limits = c(-1, 1),
  contours = c(-.2, .2, .6), cmap = "anomaly"
)
fig <- zfigure(fine, q, ncol = 2, share = TRUE, font = 9, title = "Interpolation and known surface")

zsave(fig, "t09.png", 176, 115, dpi = 180)

# Confirm that interpolation returns the original values at the survey
# positions. Then calculate the largest absolute error on the finer grid.
# Find the survey positions in the finer grid
i <- match(x, u)
stopifnot(max(abs(fine$z[i, i] - p$z)) < 1e-9)
# The largest error anywhere on the finer grid
print(max(abs(fine$z - truth)))
