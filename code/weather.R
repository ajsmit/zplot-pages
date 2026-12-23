# zplot version 2.1.0.9035
# Four ways to draw the wind and the atmosphere
# The first three panels show the same simulated wind. The last panel shows how
# temperature and moisture change with height.

# Load the package
library(zplot)

# The grid (km)
x <- seq(0, 130, length.out = 47)
y <- seq(0, 70, length.out = 33)

# Simulate the eastward (u) and northward (v) components of the wind in m/s
u <- outer(y, x, function(y, x) {
  -5.6 + 4.8 * cos(y / 5 - 4.6) + 2 * sin(x / 10 + 13)
})
v <- outer(y, x, function(y, x) {
  2.24 * sin(x / 5 + 26) + 2 * cos(y / 10 - 38)
})
speed <- sqrt(u^2 + v^2)

# Draw the speed as colours
wind <- zplot(
  speed,
  coords = list(y = y, x = x),
  cmap = rev(hcl.colors(256, "BluYl")),
  interpolate = "bilinear"
) |> zlabels(label = "Speed (m/s)", xlab = "x (km)", ylab = "y (km)")

# Add wind barbs
barbs <- zbarbs(
  wind, u, v,
  units = "m/s",
  length_mm = 5,
  spacing_mm = 9,
  hemisphere = "south"
)
barbs$title <- "a    Wind barbs"

# Add streamlines that begin at 21 positions
seeds <- expand.grid(x = c(8, 64, 113), y = seq(5, 65, by = 10))
streams <- zstream(
  wind, u, v,
  seeds = as.matrix(seeds),
  steps = 240,
  colour = "#1B3648B0"
)
streams$title <- "b    Streamlines"

# How often did the wind blow from each direction?
bearing <- atan2(-u, -v) * 180 / pi # In degrees from north
rose <- zrose(
  c(speed), c(bearing),
  breaks = c(0, 4, 8, 12, Inf),
  title = "c    Wind origins"
)

# The temperature and dew point (°C) at ten pressures (hPa)
sounding <- zskewt(
  pressure = c(1000, 925, 850, 700, 600, 500, 400, 300, 250, 200),
  temperature = c(23, 18, 15, 7, 0, -9, -20, -34, -42, -54),
  dewpoint = c(19, 16, 8, 3, -10, -20, -27, -44, -52, -60),
  title = "d    Temperature and dew point"
)

# Place the panels in two columns
fig <- zfigure(
  barbs, streams, rose, sounding,
  ncol = 2,
  font = 9,
  title = "Wind and atmospheric structure",
  subtitle = "Simulated Southern Hemisphere wind field and vertical sounding",
  caption = "Barb values in knots. The red and teal profiles show air temperature and dew point, respectively."
)

# Save the figure (width and height in mm)
zsave(fig, "weather.png", width = 185, height = 201, dpi = 190)
