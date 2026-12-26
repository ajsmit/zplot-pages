# zplot version 2.1.0.9037
# A still from a changing field
# An animation cannot be printed, so we sometimes need a single frame. We define
# a simulated wave for 12 steps and draw step seven. The colour limits are
# fixed, so a colour has the same meaning in every frame.
library(zplot)
u <- seq(-pi, pi, length.out = 80)
frame <- function(k) zplot(outer(u, u, function(y, x) sin(x + .3 * k) * cos(y)), limits = c(-1, 1), cmap = "anomaly")
movie <- zmovie(frame, 1:12, title = "Simulated wave phase")
fig <- zstill(movie, 7)

zsave(fig, "e100.png", 124, 96, dpi = 225)
