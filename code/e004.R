# zplot version 2.1.0.9037
# The highest tenth
# We use dots to mark the highest 10% of the elevations, so the colours
# underneath remain visible. Look at the code and notice that cells equal to the
# threshold are included. How would the pattern change if we used > instead of
# >=?
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
q <- quantile(a$z, .9)
fig <- zstipple(a, function(z) z >= q, "Upper decile", colour = "white")

zsave(fig, "e004.png", 124, 96, dpi = 225)
