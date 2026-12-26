# zplot version 2.1.0.9037
# Lakes and rivers of East Africa
# A reference map of Lake Victoria and the region around the lake, made entirely
# from Natural Earth data.

# Load the packages
library(rnaturalearth)
library(zplot)

# Prepare the data (base R)
# Download the populated places
places <- ne_download(
  scale = 10,
  type = "populated_places_simple",
  category = "cultural"
)

# Select nine towns on this map
named <- places$nameascii %in% c(
  "Mwanza", "Kampala", "Kisumu", "Kigali", "Nairobi",
  "Arusha", "Kigoma", "Bujumbura", "Bukoba"
)
on_map <- places$longitude >= 28 & places$longitude <= 39 &
  places$latitude >= -6 & places$latitude <= 4
towns <- places[named & on_map, ]

# Draw the figure (zplot)
# Download the map layers (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast", "lakes", "rivers", "borders"),
  download = TRUE
)

# Start with an empty map, and then add the layers, the towns and a frame
map <- zbasemap(
  projection = "mercator",
  extent = c(28, 39, -6, 4), # West, east, south and north
  coast = FALSE,
  graticule = FALSE
) |>
  zearth(
    natural_earth,
    colours = c(
      land = "#F7F4E9",
      lakes = "#93CAD7",
      rivers = "#6DA7BE",
      borders = "#A19186"
    ),
    width_mm = c(borders = 0.19, rivers = 0.16)
  ) |>
  zlayer(
    towns,
    site = "nameascii",
    fill = "#862C19", colour = "white",
    size_mm = 2
  ) |>
  zframe(interval = 1, label_interval = 2, style = "plain", grid = TRUE)

# Add the titles
fig <- zfigure(
  map,
  title = "Lakes and rivers of East Africa",
  subtitle = "Lake Victoria and the surrounding region    /    Mercator projection",
  caption = "Natural Earth, 1:10 million     /     Brown lines mark international boundaries."
)

# Save the figure (width and height in mm)
zsave(fig, "victoria.png", width = 158, height = 171, dpi = 210)
