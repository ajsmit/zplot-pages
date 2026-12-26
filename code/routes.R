# zplot version 2.1.0.9038
# Distances on a world map
# All the circles have a radius of 850 km on the ground. Their shapes on the page
# differ because the projection stretches some regions more than others.

# Load the package
library(zplot)

# Start with a map of the coastlines
map <- zbasemap()

# Add a circle at every 30° of longitude and latitude
for (lat in seq(-60, 60, by = 30)) {
  for (lon in seq(-150, 150, by = 30)) {
    map <- zcircle(map, lon, lat, radius = 850, colour = "#388188", width_mm = 0.22)
  }
}

# Add the shortest route between two positions across the Pacific Ocean
map <- zroute(
  map,
  lon = c(144, -122),
  lat = c(36, 48),
  colour = "#CC4A27", width_mm = 0.65
)

# Add the titles
fig <- zfigure(
  map,
  title = "Equal distances on the Equal Earth projection",
  caption = "Circles of radius 850 km and a geodesic across the date line. Coastlines from maps."
)

# Save the figure (width and height in mm)
zsave(fig, "routes.png", width = 180, height = 115, dpi = 180)
