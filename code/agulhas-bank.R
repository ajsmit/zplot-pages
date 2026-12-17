# zplot version 2.1.0.9017
# Depths around the Agulhas Bank
# The bank is a wide part of the continental shelf south of Africa. The colours
# show five intervals of depth.

# Load the packages
library(tidyverse)
library(rnaturalearth)
library(zplot)

# The extent of the map (west, east, south and north)
extent <- c(14, 30, -39, -29)

# Download the land and four depth contours (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  depths = c(200, 1000, 3000, 5000), # In metres
  download = TRUE
)

# Download the populated places and select five towns on this map
towns <- ne_download(
  scale = 10,
  type = "populated_places_simple",
  category = "cultural"
) |>
  filter(
    nameascii %in% c(
      "Cape Town", "East London", "Port Elizabeth", "Mossel Bay", "Saldanha"
    ),
    between(longitude, 14, 30),
    between(latitude, -39, -29)
  ) |>
  # Use the current name of the city
  mutate(nameascii = str_replace(nameascii, "Port Elizabeth", "Gqeberha"))

# Start with an empty map, and then add the depths, the towns and a frame
map <- zbasemap(
  projection = "mercator",
  extent = extent,
  coast = FALSE,
  graticule = FALSE
) |>
  zearth(
    natural_earth,
    colours = c(
      land = "#FBF7E9",
      ocean = "#DBF2EE",
      depth200 = "#A4D9D8",
      depth1000 = "#62B4BF",
      depth3000 = "#2A7094",
      depth5000 = "#19395C"
    )
  ) |>
  zlayer(
    towns,
    fill = "#803619", colour = "white",
    size_mm = 1.9
  ) |>
  znames(
    towns$longitude, towns$latitude, towns$nameascii,
    offset = cbind(
      ifelse(towns$nameascii == "Saldanha", -11, 0),
      ifelse(towns$nameascii == "Saldanha", 0, 5)
    ),
    leader = TRUE, size = 9
  ) |>
  zframe(interval = 1, label_interval = 2, width_mm = 1)

# Add the titles
fig <- zfigure(
  map,
  title = "The Agulhas Bank and adjacent basins",
  subtitle = "Southern Africa    /    Mercator projection",
  caption = "Natural Earth, 1:10 million     /     Generalised depth contours from SRTM Plus"
)

# Save the figure (width and height in mm)
zsave(fig, "agulhas-bank.png", width = 180, height = 163, dpi = 230)
