# The highest tenth
# Locate the upper decile without hiding the values beneath the pattern. Check the treatment of ties at the threshold.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
q <- quantile(a$z, .9)
fig <- zstipple(a, function(z) z >= q, "Upper decile", colour = "white")

zsave(fig, "e004.png", 168, 121, dpi = 165)
