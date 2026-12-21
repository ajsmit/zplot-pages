# zplot version 2.1.0.9034
# A densely sampled curve
# A scatter plot of 40,000 points produces a very large PDF file. We save the
# points as an image but keep the axes, labels and reference curve as lines and
# text, which remain sharp when you enlarge the figure.
library(zplot)
set.seed(21)
x <- rnorm(40000)
y <- x^2 + rnorm(length(x), sd = .4)
fig <- zplot(x, y, type = "scatter") |>
  zdense(alpha = .18, raster = TRUE) |>
  zreference(fun = function(x) x^2, colour = "#C04729")

zsave(fig, "e019.png", 124, 96, dpi = 225)
