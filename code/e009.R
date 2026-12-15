# Regions separated by a barrier
# Compare smoothing across a simulated step with smoothing restricted to either side of a boundary.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
region <- 1L + (col(a$z) > 30)
a$z <- a$z + 40 * (region - 1)
fig <- zfigure(zsmooth(a, 4), zsmooth(a, 4, region = region), share = TRUE, assume_same_units = TRUE, ncol = 2, title = "Unrestricted and restricted means")

zsave(fig, "e009.png", 168, 121, dpi = 165)
