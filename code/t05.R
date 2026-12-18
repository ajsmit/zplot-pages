# zplot version 2.1.0.9020
# Colour scales for comparing fields
library(zplot)

# Keep the units with the field
# A simulated field with a warm centre
u <- seq(-2, 2, length.out = 41)
v <- outer(u, u, function(y, x) 14 + 4 * exp(-(x^2 + y^2)))

# Use one scale for both surveys
# The first survey
a <- zplot(
  v,
  units = "degC",
  cmap = "thermal",
  label = "Temperature (°C)",
  title = "First survey",
  limits = c(14, 20)
)
# The second survey is 2 °C warmer
b <- zplot(
  v + 2,
  units = "degC",
  cmap = "thermal",
  label = "Temperature (°C)",
  title = "Second survey",
  limits = c(14, 20)
)
# Draw one colour key for both panels
fig <- zfigure(a, b, share = TRUE, ncol = 2, font = 9)
# Check the smallest and largest difference
print(range(b$z - a$z))

zsave(fig, "t05.png", 176, 115, dpi = 180)

# Suppose that the second instrument reported its temperatures in kelvin.
# Convert the measurements to degrees Celsius before you calculate the
# difference, and check that the increase is 2 °C in every cell.
# The second survey in kelvin
kelvin <- v + 2 + 273.15
# Convert to degrees Celsius, then subtract
delta <- kelvin - 273.15 - v
# Allow for rounding error
stopifnot(max(abs(delta - 2)) < 1e-10)
