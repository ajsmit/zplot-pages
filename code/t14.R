# zplot version 2.1.0.9011
# Slices and surfaces in three dimensions
library(zplot)

# Make a tilted lens
# Positions along each axis
x <- seq(-2, 2, length.out = 33)
# Squared distance from the centre, with a tilt along y
r <- outer(x, x, function(y, x) (x - .7 * y)^2 + 2 * y^2)
# Add the third dimension
v <- outer(r, x, function(r, z) exp(-r - 4 * z^2))
# The maximum is at the centre
stopifnot(v[17, 17, 17] == 1)

# Draw the slices and the surface
# Three planes through the centre
a <- zvolume(v, x, x, x,
  slices = list(x = 17, y = 17, z = 17),
  limits = c(0, 1), title = "Central planes"
)
# The surface at a concentration of 0.3
b <- zvolume(v, x, x, x,
  type = "iso", level = .3, lighting = TRUE,
  limits = c(0, 1), title = "Concentration of 0.3"
)
fig <- zmosaic(a, b, ncol = 2)

zsave(fig, "t14.png", 176, 115, dpi = 180)

# Estimate the volume with a concentration above 0.3, and again above 0.6, by
# counting cells. Which volume is larger? What have we assumed about cells at
# the edge?
# Number of cells multiplied by the volume of a cell
volume <- function(k) sum(v >= k) * diff(x)[1]^3
print(c(low = volume(.3), high = volume(.6)))
stopifnot(volume(.3) >= volume(.6))
