# zplot version 2.1.0.9033
# A survey map built in layers
# Where did we sample, and where are measurements missing? The measurements and
# stations in the Gulf of California are simulated.

# Load the packages
library(zplot)
library(rnaturalearth)

# The grid
lon <- seq(-114.45, -111.55, by = 0.1)
lat <- seq(28.05, 29.95, by = 0.1)

# Simulate an index between 0 and 1
index <- outer(lat, lon, function(y, x) {
  0.5 + 0.35 * sin(4 * (y - 28) - 2 * (x + 113)) + 0.15 * cos(6 * (x + 113))
})

# Set three patches to missing
index[4:7, 15:19] <- NA
index[13:16, 8:11] <- NA
index[18:20, 17:22] <- NA
# A measurement of zero is not the same as a missing measurement
index[9, 20] <- 0

# The positions of the five stations
stations <- data.frame(
  lon = c(-113.95, -113.41, -113.03, -112.77, -112.14),
  lat = c(29.80, 29.71, 29.40, 28.95, 28.43)
)

# The land (a scale of 10 is the most detailed and needs rnaturalearthhires)
land <- ne_countries(scale = 10, country = "Mexico", returnclass = "sf")

# Draw the index, and then add one layer at a time
map <- zmap(
  index,
  coords = list(lat = lat, lon = lon),
  projection = "mercator",
  coast = FALSE,
  graticule = FALSE,
  cmap = "Viridis",
  limits = c(0, 1)
) |>
  zlabels(label = "Simulated index") |>
  # Cross-hatching on the missing cells
  zmissing(label = "Missing observation", spacing_mm = 1.65) |>
  # The land
  zlayer(land, label = "Land", fill = "#D4D2D0", colour = "#53565A", width_mm = 0.14) |>
  # The route between the stations (4326 is the code for longitude and latitude)
  zlayer(stations, type = "lines", source_crs = 4326, colour = "#182A36", width_mm = 0.36) |>
  # The stations
  zlayer(stations, source_crs = 4326, label = "Station", size_mm = 2.5, width_mm = 0.34) |>
  zframe(interval = 0.1, label_interval = 0.5)

# Add the titles
fig <- zfigure(
  map,
  title = "Survey coverage in the Gulf of California",
  subtitle = "Simulated stations and measurements on a 0.1° grid",
  caption = "Land polygons from Natural Earth, 1:10 million     /     Cross-hatching marks missing measurements at sea"
)

# Save the figure (width and height in mm)
zsave(fig, "layers.png", width = 177, height = 157, dpi = 180)
