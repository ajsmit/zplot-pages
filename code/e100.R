# A still from a changing field
# Use one movie specification to reproduce the selected simulated wave phase. Keep colour limits fixed through the sequence.
library(zplot)
u <- seq(-pi, pi, length.out = 80)
frame <- function(k) zplot(outer(u, u, function(y, x) sin(x + .3 * k) * cos(y)), limits = c(-1, 1), cmap = "anomaly")
movie <- zmovie(frame, 1:12, title = "Simulated wave phase")
fig <- zstill(movie, 7)

zsave(fig, "e100.png", 168, 121, dpi = 165)
