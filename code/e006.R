# zplot version 2.1.0.9034
# Two estimates of neighbourhood height
# What does one faulty value do to a smoothed surface? We add a spike of 500 m
# and compare the local mean with the local median on the same colour scale. The
# median is affected much less, because it depends on the middle value in each
# neighbourhood.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
a$z[18, 26] <- 500
fig <- zfigure(zsmooth(a, 2, "mean", support = .2), zsmooth(a, 2, "median", support = .2), share = TRUE, assume_same_units = TRUE, ncol = 2, title = "Mean and median after a simulated spike")

zsave(fig, "e006.png", 124, 96, dpi = 225)
