# zplot version 2.1.0.9034
# Contours on a measured grid
# How steep is the slope of Maunga Whau? We place contours every 5 m and draw
# every fourth one as a heavier, labelled line, so that you can follow a level
# around the hill. Where the contours are close together, the slope is steep.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
fig <- zplot(volcano, coords = list(y = y, x = x), contours = seq(100, 190, 5), index_contours = seq(100, 180, 20), contour_labels = TRUE, cmap = "forest") |>
  zlabels(label = "Elevation (m)")

zsave(fig, "e001.png", 124, 96, dpi = 225)
