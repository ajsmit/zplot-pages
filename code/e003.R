# Local departure from a smooth surface
# Subtract a Gaussian local mean from the measured field. A positive residual denotes a point higher than its surroundings.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
b <- zsmooth(a, width = 3)
fig <- zplot(a$z - b$z, cmap = "anomaly", limits = c(-9, 9), label = "Residual (m)")

zsave(fig, "e003.png", 168, 121, dpi = 165)
