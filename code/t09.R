# zplot version 2.1.0.9037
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
p <- zplot(coarse, coords = list(y = x, x = x), contours = levels, scales = scale) |>
  zdeclare(units = "1")
print(p)

# Estimate the intermediate values
fine <- zregrid(p, x = u, y = u, method = "bilinear")
zdescribe(fine)

# Compare with direct calculation
q <- zplot(truth, coords = list(y = u, x = u), contours = levels, scales = scale) |>
  zdeclare(units = "1")
fig <- zfigure(zlabels(fine, title = "Interpolated"),
  zlabels(q, title = "Calculated"),
  ncol = 2, share = TRUE, font = 9
)


zsave(fig, "t09.png", 176, 115, dpi = 180)

# Confirm that interpolation returns the original values at the survey
# positions. Then calculate the largest absolute error on the finer grid.
# Find the survey positions in the finer grid
i <- match(x, u)
stopifnot(max(abs(fine$z[i, i] - p$z)) < 1e-9)
# The largest error anywhere on the finer grid
print(max(abs(fine$z - truth)))

# How well does the interpolated ridge follow a transect?
track <- function(field) {
  ztransect(field,
    x = c(-4, 4), y = c(0, 0), spacing = 0.125,
    method = "bilinear"
  )
}
estimated <- track(fine)
calculated <- track(q)
head(estimated)
profiles <- zfigure(
  zplot(estimated$distance, estimated$value, type = "line") |>
    zlabels(title = "Interpolated"),
  zplot(calculated$distance, calculated$value, type = "line") |>
    zlabels(title = "Calculated"),
  ncol = 1, share = "both"
)
profiles <- zlabels(profiles, xlab = "Distance along route", ylab = "Ridge height")
zsave(profiles, "lesson09-ridge.png", 154, 130, dpi = 215)

# When is a transect a terrain profile?
if (requireNamespace("sf", quietly = TRUE)) {
  site <- list(northing = 6200000 + 100 * u, easting = 300000 + 100 * u)
  terrain <- zplot(100 * truth, coords = site, x = "easting") |>
    zdeclare(units = "m") |>
    zdeclare(crs = 32734)
  section <- zprofile(terrain, c(299600, 300400), c(6200000, 6200000),
    spacing = 10, exaggeration = 2
  )
  head(section$transect)
  zsave(section, "lesson09-terrain.png", 154, 101, dpi = 215)
} else {
  message("For lesson09-terrain.png install sf.")
}
