# zplot version 2.1.0.9033
# Reporting gusts and calm winds
# This figure is a guide to wind barbs. A short feather is 5 knots, a long
# feather is 10 knots, and a flag is 50 knots. A circle represents calm
# conditions, and one of the six stations also reports a gust of 25 knots.
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x)) |> zlabels(label = "Simulated speed")
fig <- zbarbs(p, x = c(-2, 0, 2, -2, 0, 2), y = rep(c(-1, 1), each = 3), speed = c(0, 5, 15, 25, 50, 65), bearing = c(NA, 45, 90, 135, 180, 240), gust = c(NA, NA, 25, NA, NA, NA), length_mm = 9, colour = "white")

zsave(fig, "e060.png", 124, 96, dpi = 225)
