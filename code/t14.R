# Inside a three-dimensional field
library(zplot)

# Construct a tilted lens
x <- seq(-2, 2, length.out = 33)
r <- outer(x, x, function(y, x) (x - .7 * y)^2 + 2 * y^2)
v <- outer(r, x, function(r, z) exp(-r - 4 * z^2))
stopifnot(v[17, 17, 17] == 1)

# Choose what to show
a <- zvolume(v, x, x, x,
  slices = list(x = 17, y = 17, z = 17),
  limits = c(0, 1), title = "Central planes"
)
b <- zvolume(v, x, x, x,
  type = "iso", level = .3, lighting = TRUE,
  limits = c(0, 1), title = "Concentration of 0.3"
)
fig <- zmosaic(a, b, ncol = 2)

zsave(fig, "t14.png", 176, 115, dpi = 180)

# Estimate the volume above two thresholds by counting cells. Which threshold gives the larger volume? What approximation have you made at the boundary?
volume <- function(k) sum(v >= k) * diff(x)[1]^3
print(c(low = volume(.3), high = volume(.6)))
stopifnot(volume(.3) >= volume(.6))
