# zplot version 2.1.0.9037
# An elevation frequency curve
# What fraction of the hill is higher than a chosen elevation? This curve gives
# the answer for every elevation at once. Every cell covers 100 square metres,
# so the cells have equal weights, and you can check the curve at 150 m with the
# direct count that the code prints.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
h <- as.vector(a$z)
fig <- zdistribution(h, "empirical", weights = rep(100, length(h)), complement = TRUE, xlab = "Elevation (m)")
print(mean(h > 150))

zsave(fig, "e010.png", 124, 96, dpi = 225)
