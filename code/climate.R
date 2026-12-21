# zplot version 2.1.0.9033
# The climates of the world
# Where do people live, and in which climate? The colours show 30 climate
# classes, the small dots show populated places and the numbers show ten cities.

# Load the packages
library(terra)
library(rnaturalearth)
library(zplot)

# Prepare the data (base R)
# Download the climate classes of Beck et al. (2023) (only the first time)
if (!file.exists("climate.tif")) {
  download.file(
    "https://data.naturalcapitalalliance.stanford.edu/download/global/koppen_geiger_climatezones/koppen_geiger_climatezones_1991_2020_1km.tif",
    destfile = "climate.tif", mode = "wb"
  )
}
climate <- rast("climate.tif")

# The 30 climate classes and their colours
classes <- c(
  # Tropical
  Af = "#8276D1", Am = "#869FEC", Aw = "#AACFED",
  # Arid
  BWh = "#F8A6A0", BWk = "#F9D4C6", BSh = "#F7C67E", BSk = "#FDE7AD",
  # Temperate
  Csa = "#FFEA72", Csb = "#DBCA70", Csc = "#BFA66F",
  Cwa = "#AEE3B8", Cwb = "#75B990", Cwc = "#45947D",
  Cfa = "#D6E592", Cfb = "#97D178", Cfc = "#66AA5B",
  # Cold
  Dsa = "#E895D2", Dsb = "#CA7BAD", Dsc = "#DEB1C9", Dsd = "#A9849F",
  Dwa = "#DDD7F9", Dwb = "#BDBDE4", Dwc = "#9A93BE", Dwd = "#76608C",
  Dfa = "#77D9E8", Dfb = "#A9DFEB", Dfc = "#8EBCC3", Dfd = "#6592AB",
  # Polar
  ET = "#E4E1DA", EF = "#BABDC0"
)

# The classes with the same letter are in the same row of the key
key_rows <- rep(letters[1:9], times = c(3, 4, 3, 3, 3, 4, 4, 4, 2))

# Keep one cell in every 12 by 12 (the result has a resolution of 0.1°)
world <- spatSample(climate, size = c(1800, 3600), method = "regular", as.raster = TRUE)

# Download the populated places
places <- ne_download(
  scale = 10,
  type = "populated_places_simple",
  category = "cultural"
)

# Select ten cities and number them
city_names <- c(
  "Mexico City", "Buenos Aires", "London", "Lagos", "Cape Town",
  "Cairo", "New Delhi", "Beijing", "Tokyo", "Melbourne"
)
cities <- places[places$nameascii %in% city_names, ]
# Some names occur more than once, so keep the largest city
largest <- ave(cities$pop_max, cities$nameascii, FUN = max)
cities <- cities[cities$pop_max == largest, ]
# Put the cities in the order of the caption and number them
cities <- cities[order(match(cities$nameascii, city_names)), ]
cities$id <- seq_len(nrow(cities))

# Draw the figure (zplot)
# Draw the climate classes, and then add the places and the cities
map <- zmap(
  as.matrix(world, wide = TRUE),
  coords = list(lat = yFromRow(world), lon = xFromCol(world)),
  projection = "robinson",
  extent = c(-180, 180, -57, 85), # West, east, south and north
  coast = FALSE,
  graticule = FALSE,
  border = FALSE,
  missing = "white"
) |>
  zlabels(label = "Köppen–Geiger climate classes") |>
  zclasses(classes, groups = key_rows) |>
  zlayer(
    places,
    fill = "#9D271A", colour = NA,
    size_mm = 0.29, alpha = 0.76,
    label = "Populated places"
  ) |>
  zlayer(
    cities,
    fill = "#11191E", colour = "white",
    size_mm = 2.1, width_mm = 0.17,
    label = "Selected cities"
  ) |>
  # Position each number beside its city, in the order of the caption.
  znames(
    cities$longitude, cities$latitude, as.character(cities$id),
    offset = rbind(
      c(-4, -3), c(4, -2), c(-4, 3), c(-4, -3), c(-4, -2),
      c(3, 3), c(-3, 3), c(-3, 3), c(4, -2), c(3, -3)
    ),
    leader = TRUE, size = 9
  )

# List the cities below the map, five on each line
city_list <- paste(1:10, city_names)

# Add the titles
fig <- zfigure(
  map,
  title = "Climate and settlement across continents",
  subtitle = "1991–2020 climate classes    /    Robinson projection",
  caption = paste(
    paste(city_list[1:5], collapse = "     "),
    paste(city_list[6:10], collapse = "     "),
    "Beck et al. (2023), sampled at 0.1°     /     Natural Earth populated places, 1:10 million",
    sep = "\n"
  )
)

# Save the figure (width and height in mm)
zsave(fig, "climate.png", width = 196, height = 154, dpi = 240)
