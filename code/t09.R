# zplot version 2.1.0.9032
# How interpolation affects contours
library(zplot)

# Choose a surface that we know
# The height of the ridge at any position
ridge <- function(y, x) exp(-((x - .5 * y)^2) / 2) * cos(y / 2)
# The survey grid, then the finer grid
x <- seq(-4, 4, 1)
u <- seq(-4, 4, .125)
coarse <- outer(x, x, ridge)
truth <- outer(u, u, ridge)

# Compare the surfaces at the same positions
# Draw the survey grid
levels <- c(-0.2, 0.2, 0.6)
scale <- list(limits = c(-1, 1), cmap = "anomaly")
p <- zplot(coarse, coords = list(y = x, x = x), units = "1",
           contours = levels, scales = scale)
print(p)

# Estimate the intermediate values
fine <- zregrid(p, x = u, y = u, method = "bilinear")
zdescribe(fine)

# Compare with direct calculation
q <- zplot(truth, coords = list(y = u, x = u), units = "1",
           contours = levels, scales = scale)
fig <- zfigure(zlabels(fine, title = "Interpolated"),
               zlabels(q, title = "Calculated"), ncol = 2, share = TRUE, font = 9)


zsave(fig, "t09.png", 176, 115, dpi = 180)

# Confirm that interpolation returns the original values at the survey
# positions. Then calculate the largest absolute error on the finer grid.
# Find the survey positions in the finer grid
i <- match(x, u)
stopifnot(max(abs(fine$z[i, i] - p$z)) < 1e-9)
# The largest error anywhere on the finer grid
print(max(abs(fine$z - truth)))
