# zplot version 2.1.0.9003
# A finite search radius
# Should we estimate a value where there is no station nearby? In this example
# we use only stations within a radius of 0.12, and we leave a cell empty if it
# has none. Cross-hatching marks the empty cells.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fig <- zgrid(x, y, z, gx, gx, "idw", radius = .12) |> zmissing()

zsave(fig, "e013.png", 124, 96, dpi = 225)
