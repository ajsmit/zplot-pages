# A densely sampled curve
# Rasterise the point cloud separately so axis lettering and reference lines remain sharp in a PDF.
library(zplot)
set.seed(21)
x <- rnorm(40000)
y <- x^2 + rnorm(length(x), sd = .4)
fig <- zplot(x, y, type = "scatter") |>
  zdense(alpha = .18, raster = TRUE) |>
  zcurve(function(x) x^2, colour = "#C04729")

zsave(fig, "e019.png", 168, 121, dpi = 165)
