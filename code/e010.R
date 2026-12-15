# An elevation frequency curve
# Weight each complete grid cell by its area. Compare the fraction above a chosen elevation with a direct count.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x), label = "Elevation (m)", xlab = "Column distance (m)", ylab = "Row distance (m)")
h <- as.vector(a$z)
fig <- zempirical(h, weights = rep(100, length(h)), complement = TRUE, xlab = "Elevation (m)")
print(mean(h > 150))

zsave(fig, "e010.png", 168, 121, dpi = 165)
