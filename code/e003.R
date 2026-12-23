# zplot version 2.1.0.9035
# Local departure from a smooth surface
# Which parts of the hill are higher than their surroundings? We calculate a
# Gaussian local mean and subtract it from the measured elevations. Positive
# residuals are higher than the local mean and negative residuals are lower.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
b <- zsmooth(a, width = 3)
fig <- zplot(a$z - b$z, cmap = "anomaly", limits = c(-9, 9)) |> zlabels(label = "Residual (m)")

zsave(fig, "e003.png", 124, 96, dpi = 225)
