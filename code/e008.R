# zplot version 2.1.0.9038
# Coarser survey blocks
# We can summarise the 10 m cells as area means over blocks of 50 m. With
# support = .8, a block needs valid data over at least 80% of its area before we
# accept its mean, which is useful near edges and gaps.
library(zplot)
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))
a <- zplot(volcano, coords = list(y = y, x = x)) |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Column distance (m)",
    ylab = "Row distance (m)"
  )
fig <- zregrid(a, x = seq(30, 580, 50), y = seq(30, 830, 50), method = "area", support = .8)

zsave(fig, "e008.png", 124, 96, dpi = 225)
