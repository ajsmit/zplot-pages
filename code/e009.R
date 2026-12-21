# zplot version 2.1.0.9034
# Regions separated by a barrier
# A fault or a narrow peninsula can separate two places that are close together.
# We simulate a step in elevation and smooth the surface twice. In the second
# panel each side is smoothed separately, so values from one side do not affect
# the other.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
region <- 1L + (col(a$z) > 30)
a$z <- a$z + 40 * (region - 1)
fig <- zfigure(zsmooth(a, 4), zsmooth(a, 4, region = region), share = TRUE, assume_same_units = TRUE, ncol = 2, title = "Unrestricted and restricted means")

zsave(fig, "e009.png", 124, 96, dpi = 225)
