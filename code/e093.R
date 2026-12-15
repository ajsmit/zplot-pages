# Occupied volume
# Count cells above a concentration threshold. Multiply by the cell volume to estimate the occupied volume in cubic grid units.
library(zplot)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
print(sum(v > .35) * diff(u)[1]^3)
fig <- zvolume(v, u, u, u, type = "blocks", level = .35, limits = c(0, 1))

zsave(fig, "e093.png", 168, 121, dpi = 165)
