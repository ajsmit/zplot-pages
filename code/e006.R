# Two estimates of neighbourhood height
# Add an isolated outlier. Compare the response of the local mean and median on a shared scale.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
a$z[18, 26] <- 500
fig <- zfigure(zsmooth(a, 2, "mean", support = .2), zsmooth(a, 2, "median", support = .2), share = TRUE, assume_same_units = TRUE, ncol = 2, title = "Mean and median after a simulated spike")

zsave(fig, "e006.png", 168, 121, dpi = 165)
