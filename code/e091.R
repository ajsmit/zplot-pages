# zplot version 2.1.0.9036
# Cross-sections through a volume
# How does a concentration change inside a volume? We cut three planes through
# the centre of a simulated body. Each plane shows the concentrations along two
# of the axes. See Lesson 14 for a comparison with an isosurface.
library(zplot)
library(zplot3d)
u <- seq(-2, 2, length.out = 29)
r <- outer(u, u, function(y, x) (x - .4 * y)^2 + y^2)
v <- outer(r, u, function(r, z) exp(-r - 2 * z^2))
fig <- zvolume(v, u, u, u, slices = list(x = 15, y = 15, z = 15), limits = c(0, 1), label = "Concentration")

zsave(fig, "e091.png", 124, 96, dpi = 225)
