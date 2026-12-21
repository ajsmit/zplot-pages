# zplot version 2.1.0.9034
# Agreement among four simulations
# Where do at least three of the four simulations give a positive anomaly? Dots
# mark these cells on the map. The section shows how one longitude changes.

# Load the package
library(zplot)

# The grid and the dates
lon <- seq(12, 24, by = 0.25)
lat <- seq(-36, -26, by = 0.25)
day <- 0:30

# Simulate an anomaly that varies in space and time
space <- outer(lat, lon, function(y, x) sin(y + x / 3))
anomaly <- outer(space, cos(day / 6), "+")

# Name the dimensions in array order
xyt <- list(lat = lat, lon = lon, time = as.Date("2024-01-01") + day)

# The map: fix the day
map <- zplot(
  anomaly,
  coords = xyt,
  at = list(time = as.Date("2024-01-12")),
  cmap = "anomaly",
  limits = c(-2, 2)
) |>
  zdeclare(units = "K") |>
  zlabels(label = "Simulated anomaly (K)")

# Make four simulations by adding a constant to the map
simulations <- outer(map$z, c(-0.75, -0.25, 0.25, 0.75), "+")
# The first simulation has no data in the first ten rows
simulations[1:10, , 1] <- NA

# The fraction of the available simulations that are positive in each cell
agreement <- apply(simulations > 0, c(1, 2), mean, na.rm = TRUE)

# Add the dots, and a line at the longitude of the section
map <- map |>
  zstipple(agreement >= 0.75, "At least 75% positive", by_position = TRUE) |>
  zmark(18, range(lat), "line", colour = "black")

# The section: fix the longitude
section <- zplot(
  anomaly,
  coords = xyt,
  at = list(lon = 18),
  cmap = "anomaly",
  limits = c(-2, 2)
) |>
  zdeclare(units = "K") |>
  zlabels(label = "Simulated anomaly (K)")

# Place the panels side by side with one colour scale
fig <- zfigure(
  map, section,
  ncol = 2,
  share = TRUE,
  font = 8,
  title = "Simulated field and section at 18 E"
)

# Save the figure (width and height in mm)
zsave(fig, "section.png", width = 185, height = 101, dpi = 200)
