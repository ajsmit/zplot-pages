# zplot version 2.1.0.9020
# A coastal survey
# A chart with a survey route, four stations and a buoy on the Agulhas Bank. The
# observations are simulated.

# Load the package
library(zplot)

# Download the land and the coastline (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast"),
  download = TRUE
)

# The positions of the stations and the towns
stations <- data.frame(
  name = c("A", "B", "C", "D"),
  lon = c(16, 18, 21, 23),
  lat = c(-33, -35, -35.7, -34.9)
)
towns <- data.frame(
  name = c("Cape Town", "Mossel Bay"),
  lon = c(18.43, 22.46),
  lat = c(-33.92, -34.18)
)

# Start with an empty map
map <- zbasemap(
  projection = "mercator",
  extent = c(14, 24, -37, -31), # West, east, south and north
  coast = FALSE,
  graticule = FALSE
) |>
  zearth(natural_earth, key = FALSE) |>
  # The colours, the north arrow and the scale bar
  zcartography("marine", north = "true", scale_km = 100, at = c(15, -36)) |>
  zframe(interval = 1, label_interval = 2, width_mm = 0.8)

# Add the observations
map <- map |>
  zroute(stations$lon, stations$lat, colour = "#AA4727", width = 0.4) |>
  zsymbol(stations$lon, stations$lat, "station", size = 2.6, fill = "#F9B351") |>
  # Place the letters 3.1 mm above the stations
  zmark(
    stations$lon, stations$lat, "text",
    text = stations$name, size = 7, offset = c(0, 3.1)
  ) |>
  zsymbol(17.4, -32.4, "buoy", size = 3, fill = "white") |>
  znames(towns$lon, towns$lat, towns$name, size = 7)

# Add the titles
fig <- zfigure(
  map,
  title = "Agulhas Bank survey",
  subtitle = "Simulated observations   /   Mercator",
  caption = "Circles A to D mark stations along the survey route. The diamond marks a buoy.\nNatural Earth, 1:10 million."
)

# Save the figure (width and height in mm)
zsave(fig, "survey-proof.png", width = 180, height = 177, dpi = 190)
