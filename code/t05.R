# zplot version 2.1.0.9034
# Colour scales for comparing fields
library(zplot)

# Keep the units with the field
# A simulated field with a warm centre
u <- seq(-2, 2, length.out = 41)
v <- outer(u, u, function(y, x) 14 + 4 * exp(-(x^2 + y^2)))
second <- v + 2

# Use one scale for both surveys
# Check both ranges
range(v)
range(second)
scale <- list(cmap = "thermal", limits = c(14, 20))

# Use the same colour for the same temperature
a <- zplot(v, scales = scale) |>
  zdeclare(units = "degC") |>
  zlabels(label = "Temperature", title = "First survey")
b <- zplot(second, scales = scale) |>
  zdeclare(units = "degC") |>
  zlabels(label = "Temperature", title = "Second survey")

# Draw one colour scale
fig <- zfigure(a, b, share = TRUE, ncol = 2, font = 9)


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

# Do the same intervals survive a change of units?
kelvin <- zconvert(a, "K", function(x) x + 273.15)
cuts <- c(15, 16, 17)
bands <- zfigure(
  zbands(a, breaks = cuts),
  zbands(kelvin, breaks = cuts + 273.15),
  ncol = 2, font = 9
)
zsave(bands, "lesson05-kelvin.png", 176, 101, dpi = 215)
