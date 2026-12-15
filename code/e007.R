# Regrid to unequal spacing
# Sample a regular surface more densely in the middle of the study area. The original survey still determines spatial resolution.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
gx <- sort(unique(c(seq(10, 610, 30), seq(200, 400, 5))))
fig <- zregrid(a, x = gx, y = y, method = "bilinear")

zsave(fig, "e007.png", 168, 121, dpi = 165)
