# Coarser survey blocks
# Compute area means over 50 m blocks. Set the minimum valid fraction before summarising cells close to an edge.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
fig <- zregrid(a, x = seq(30, 580, 50), y = seq(30, 830, 50), method = "area", support = .8)

zsave(fig, "e008.png", 168, 121, dpi = 165)
