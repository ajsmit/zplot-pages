# zplot version 2.1.0.9034
# Regrid to unequal spacing
# Sometimes we need a finer grid in only one part of the study area. Here we
# interpolate to closely spaced columns in the middle of the hill. Remember that
# the new values are estimates, and that the original 10 m survey still
# determines how much detail we can resolve.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
gx <- sort(unique(c(seq(10, 610, 30), seq(200, 400, 5))))
fig <- zregrid(a, x = gx, y = y, method = "bilinear")

zsave(fig, "e007.png", 124, 96, dpi = 225)
