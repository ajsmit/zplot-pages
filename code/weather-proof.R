# zplot version 2.1.0.9034
# A weather chart
# A cold front, a warm front and the wind at six stations in southern Africa. The
# observations are simulated.

# Load the package
library(zplot)

# Download the land and the coastline (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast"),
  download = TRUE
)

# The wind at each station: the speed in knots and the direction from which the
# wind blows in degrees
wind <- data.frame(
  lon = c(15, 20, 23, 27, 30, 25),
  lat = c(-30, -29, -32, -30, -28, -38),
  speed = c(10, 15, 25, 35, 5, 50),
  from = c(270, 300, 320, 30, 180, 90)
)

# Start with an empty map
map <- zbasemap(
  projection = "mercator",
  extent = c(12, 32, -40, -26), # West, east, south and north
  coast = FALSE,
  graticule = FALSE
) |>
  zearth(natural_earth, key = FALSE) |>
  # The colours, the north arrow and the scale bar
  zcartography("thematic", north = "true", scale_km = 250, at = c(14, -38)) |>
  zframe(interval = 1, label_interval = 2, width_mm = 0.8)

# Add the fronts and the wind
map <- map |>
  zline(
    x = c(14, 17, 20, 21), y = c(-34, -33, -34, -36),
    type = "cold", colour = "#306998", spacing_mm = 5
  ) |>
  zline(
    x = c(21, 25, 28, 31), y = c(-36, -36, -35, -33),
    type = "warm", colour = "#C74B32", spacing_mm = 5
  ) |>
  zbarbs(
    x = wind$lon, y = wind$lat,
    speed = wind$speed, bearing = wind$from,
    length_mm = 6,
    spacing_mm = 0, # Draw all the stations
    hemisphere = "south"
  )

# Add the titles
fig <- zfigure(
  map,
  title = "Southern Africa winds",
  subtitle = "Simulated observations   /   Mercator",
  caption = "Barbs point upwind. A half barb represents 5 kn, a full barb 10 kn and a flag 50 kn. Triangles mark the cold front and semicircles the warm front.\nNatural Earth, 1:10 million."
)

# Save the figure (width and height in mm)
zsave(fig, "weather-proof.png", width = 180, height = 177, dpi = 190)
