# zplot version 2.1.0.9015
library(zplot)

pen <- zstrokes("standard", head = "curved")
p <- zplot(matrix(1, 22, 84),
  cmap = c("white", "white"),
  limits = c(0, 1), aspect = "equal", strokes = pen
)

x <- seq(5, 80, length.out = 301)
y <- 7 + 2.7 * sin(2 * pi * (x - 5) / 75)
p <- p |>
  zmark(5, 16, "arrows", 80, 16, colour = "#193848") |>
  zmark(x, y, "line", arrow_at = c(.25, .6, .9), colour = "#08786F")

fig <- zcompose(p, function(p, dpi) zdraw(p, dpi, bare = TRUE))
zsave(fig, "stroke-sample.png", 84, 22, dpi = 508)
