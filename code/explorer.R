# zplot version 2.1.0.9036
# Explore a field by map, time and depth
# Select a position on the map, and see how the temperature changes through time,
# with depth and along a line. The temperatures are simulated. You can also make
# the selections with the mouse if you run print(zstudio(session)).

# Load the package
library(zplot)

# The grid
lon <- seq(12, 18, by = 0.1)
lat <- seq(-35, -31, by = 0.1)

# Simulate the surface temperature, with one missing value
surface <- outer(lat, lon, function(y, x) {
  18 - 0.66 * (x - 12) + 1.1 * cos(2 * y + x) + 0.22 * (y + 32)
})
surface[1, 1] <- NA

# Add a seasonal cycle of 12 months during two years
month <- 1:24
series <- outer(surface, 2 * sin(2 * pi * month / 12), "+")

# The temperature decreases with depth (m)
depth <- seq(0, 150, by = 5)
profiles <- outer(surface, -7 * (1 - exp(-depth / 50)), "+")

# Two stations
stations <- data.frame(lon = c(13, 16), lat = c(-34, -32))

# Draw the map, and then add the route, the stations and a label
map <- zmap(
  surface,
  coords = list(lat = lat, lon = lon),
  projection = "mercator",
  coast = FALSE,
  cmap = "thermal"
) |>
  zdeclare(units = "degC") |>
  zlabels(label = "Temperature (degC)") |>
  zmissing() |>
  # 4326 is the code for longitude and latitude
  zlayer(stations, type = "lines", source_crs = 4326, colour = "#254B63") |>
  zlayer(stations, source_crs = 4326, fill = "white") |>
  znames(13, -34, "West")

# Combine the map with the time series and the profiles
session <- zexplore(
  map,
  series = series,
  time = as.Date("2020-01-01") + 30 * (month - 1),
  profiles = profiles,
  depth = depth,
  layers = c("Route", "Stations"),
  source = "Simulated temperature (degC)",
  attribution = "zplot example. Depth in metres."
)

# Make the same changes that you can make with the mouse
session <- session |>
  # Add contours
  zaction("contours", levels = 15:18) |>
  # Draw the route on top of the stations
  zaction("layer", name = "Route", position = 2) |>
  # Move the label (mm)
  zaction("label", name = "West", x = 3.75, y = 6.5) |>
  # Draw a line between two positions
  zaction("vertex", x = 13.6, y = -33.9) |>
  zaction("vertex", x = 16.3, y = -32.5) |>
  # Select the position for the time series and the profile
  zaction("select", x = 16.3, y = -32.5)

# Save the map and the other views (width and height in mm)
zsave(zviews(session), "explorer.png", width = 200, height = 160, dpi = 210)
