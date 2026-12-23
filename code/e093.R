# zplot version 2.1.0.9035
# Occupied volume
# To estimate a volume, we count the cells above a threshold and multiply by the
# volume of one cell. The blocks in the figure are the cells that we counted. At
# a threshold of 0.35, the estimate is 3.2 cubic units.
library(zplot)
library(zplot3d)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
print(sum(v > .35) * diff(u)[1]^3)
fig <- zvolume(v, u, u, u, type = "blocks", level = .35, limits = c(0, 1))

zsave(fig, "e093.png", 124, 96, dpi = 225)
