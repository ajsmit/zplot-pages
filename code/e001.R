# Contours on a measured grid
# Use ten metre spacing along each axis of the Maunga Whau grid. Emphasise every fourth contour to help trace a slope.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
fig <- zplot(volcano, coords = list(y = y, x = x), contours = seq(100, 190, 5), index_contours = seq(100, 180, 20), contour_labels = TRUE, label = "Elevation (m)", cmap = "forest")

zsave(fig, "e001.png", 168, 121, dpi = 165)
