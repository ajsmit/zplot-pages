# zplot version 2.1.0.9037
# The shape of a map at three latitudes
# A degree of longitude becomes shorter towards the poles. If zplot draws the
# maps in the correct proportions, a line 100 km from the centre is a circle.

# Load the package
library(zplot)

# The distance in km between a centre and other positions (haversine formula)
distance_km <- function(lat, lon, centre_lat, centre_lon) {
  rad <- pi / 180 # Convert degrees to radians
  a <- sin((lat - centre_lat) * rad / 2)^2 +
    cos(lat * rad) * cos(centre_lat * rad) * sin((lon - centre_lon) * rad / 2)^2
  2 * 6371 * asin(sqrt(a)) # The radius of the Earth is 6371 km
}

# A function that draws the distances around one latitude
draw_latitude <- function(latitude, title) {
  # A grid that spans 4 degrees in both directions
  offset <- seq(-1.99, 1.99, length.out = 200)
  lat <- latitude + offset
  lon <- 12 + offset
  distance <- outer(lat, lon, distance_km, centre_lat = latitude, centre_lon = 12)

  zplot(
    distance,
    coords = list(lat = lat, lon = lon),
    cmap = "tide",
    limits = c(0, 320),
    contours = 100,
    contour_labels = TRUE
  ) |>
    zdeclare(units = "km") |>
    zlabels(label = "Distance from the centre (km)", title = title)
}

# Draw three latitudes side by side with one colour scale
fig <- zfigure(
  draw_latitude(0, "a    Equator"),
  draw_latitude(-17, "b    17°S"),
  draw_latitude(60, "c    60°N"),
  ncol = 3,
  share = TRUE,
  title = "Map proportions at three latitudes",
  subtitle = "Each map spans 4° of longitude and 4° of latitude.",
  caption = "White contours mark 100 km from each centre on a sphere of radius 6,371 km."
)

# Save the figure (width and height in mm)
zsave(fig, "aspect.png", width = 210, height = 118, dpi = 180)
