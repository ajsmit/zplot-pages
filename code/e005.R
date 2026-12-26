# zplot version 2.1.0.9038
# A missing transect
# Imagine that a strip of the survey was lost. We replace the elevations in the
# strip with missing values and mark them with cross-hatching, so that nobody
# can mistake the gap for low ground.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
a$z[20:48, 28:31] <- NA
fig <- zmissing(a, cross = TRUE)

zsave(fig, "e005.png", 124, 96, dpi = 225)
