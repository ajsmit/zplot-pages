# Hypsometric bands
# Use explicit class boundaries so the uppermost band always means the same elevation range.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
fig <- zbands(a, breaks = seq(90, 200, 10))

zsave(fig, "e002.png", 168, 121, dpi = 165)
