# Cross-sections through a volume
# Cut the same simulated concentration field along three planes. The selected indices place every plane through the central cell.
library(zplot)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
fig <- zvolume(v, u, u, u, slices = list(x = 15, y = 15, z = 15), limits = c(0, 1), label = "Concentration")

zsave(fig, "e091.png", 168, 121, dpi = 165)
