# zplot version 2.1.0.9037
# A map of geological structures
# A fault, a contact between two rock units, and the direction and dip of rock
# layers in the Cape Fold Belt. The observations are simulated.

# Load the package
library(zplot)

# Download the land and the coastline (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast"),
  download = TRUE
)

# The positions at which we measured the strike and the dip (degrees)
bedding <- data.frame(
  lon = c(19, 19.7, 20.4),
  lat = c(-32.5, -33, -32.65),
  strike = c(30, 70, 10),
  dip = c(20, 45, 65)
)
foliation <- data.frame(
  lon = c(20, 20.9),
  lat = c(-33.7, -33.27),
  strike = c(55, 135),
  dip = c(35, 80)
)

# Start with an empty map
map <- zbasemap(
  projection = "mercator",
  extent = c(18.5, 21.5, -34, -32), # West, east, south and north
  coast = FALSE,
  graticule = FALSE
) |>
  zearth(natural_earth, key = FALSE) |>
  # The colours, the north arrow and the scale bar
  zcartography("topographic", north = "true", scale_km = 25, at = c(18.77, -33.78)) |>
  zframe(interval = 0.25, label_interval = 0.5, width_mm = 0.8)

# Add the fault, the contact and the measurements
map <- map |>
  zline(
    x = c(19.2, 19.85, 20.6, 21.3), y = c(-33.88, -33.4, -33.2, -32.3),
    type = "fault", colour = "#943730", width_mm = 0.35, spacing_mm = 4
  ) |>
  zline(
    x = c(18.94, 19.35, 20.05, 20.8), y = c(-33.25, -32.85, -32.8, -32.1),
    type = "contact", colour = "#345765", width_mm = 0.38
  ) |>
  zsymbol(
    bedding$lon, bedding$lat, "bedding",
    size_mm = 4, strike = bedding$strike, dip = bedding$dip
  ) |>
  zsymbol(
    foliation$lon, foliation$lat, "foliation",
    size_mm = 4, strike = foliation$strike, dip = foliation$dip
  )

# Add the titles
fig <- zfigure(
  map,
  title = "Cape Fold Belt structures",
  subtitle = "Simulated observations   /   Mercator",
  caption = "Ticks show dip direction and numbers give dip in degrees. Open triangles mark foliation. Teeth mark a thrust fault. The plain line marks a contact.\nNatural Earth, 1:10 million."
)

# Save the figure (width and height in mm)
zsave(fig, "structure-proof.png", width = 180, height = 177, dpi = 190)
