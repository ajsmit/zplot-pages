# zplot version 2.1.0.9036
# Hypsometric bands
# Here we divide the elevations into bands of 10 m. Because we define the breaks
# ourselves, a colour always represents the same range of elevations, and you
# can compare this map with another one that uses the same breaks.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
fig <- zbands(a, breaks = seq(90, 200, 10))

zsave(fig, "e002.png", 124, 96, dpi = 225)
