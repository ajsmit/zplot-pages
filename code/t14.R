# zplot version 2.1.0.9038
# Slices and surfaces in three dimensions
library(zplot)

# Make a tilted lens
# zvolume() comes from the zplot3d package
library(zplot3d)

# Positions along each axis
x <- seq(-2, 2, length.out = 33)
# Squared distance from the centre, with a tilt along y
r <- outer(x, x, function(y, x) (x - .7 * y)^2 + 2 * y^2)
# Add the third dimension
v <- outer(r, x, function(r, z) exp(-r - 4 * z^2))
# The maximum is at the centre
stopifnot(v[17, 17, 17] == 1)

# Draw the slices and the surface
# Check the centre in two dimensions
centre <- zplot(v[, , 17], coords = list(y = x, x = x), limits = c(0, 1))
print(centre)

# Cut through the centre
a <- zvolume(v, x, x, x,
  slices = list(x = 17, y = 17, z = 17),
  limits = c(0, 1), title = "Central planes"
)
print(a)

# Draw one concentration surface
b <- zvolume(v, x, x, x,
  type = "iso", level = 0.3, lighting = TRUE,
  limits = c(0, 1), title = "Concentration of 0.3"
)
fig <- zlayout(a, b, ncol = 2)


zsave(fig, "t14.png", 176, 115, dpi = 180)

# Estimate the volume with a concentration above 0.3, and again above 0.6, by
# counting cells. Which volume is larger? What have we assumed about cells at
# the edge?
# The volume of one cell
cell <- diff(x)[1]^3
# Number of cells multiplied by the volume of a cell
low <- sum(v >= .3) * cell
high <- sum(v >= .6) * cell
print(c(low = low, high = high))
stopifnot(low >= high)

# Where is the central section?
across <- zplot(x, v[17, , 17], type = "line") |>
  zlabels(xlab = "x", ylab = "Concentration")
locator <- centre |>
  zmark(range(x), c(0, 0), "line", colour = "white") |>
  zinset(across, box = c(.02, .02, .46, .46))
zsave(locator, "lesson14-locator.png", 154, 101, dpi = 215)
