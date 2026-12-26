# zplot version 2.1.0.9037
# The climates of southern Africa
# The same climate classes as on the world map, at their full resolution.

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

# Select southern Africa (west, east, south and north)
region <- crop(climate, ext(11, 36, -36, -16))

# Find the classes that occur in the region
present <- sort(unique(values(region, na.rm = TRUE)))

# Download the populated places
places <- ne_download(
  scale = 10,
  type = "populated_places_simple",
  category = "cultural"
)

# Select nine cities
cities <- places[places$nameascii %in% c(
  "Windhoek", "Upington", "Cape Town", "Johannesburg", "Gaborone",
  "Maputo", "Durban", "Harare", "Bloemfontein"
), ]

# Draw the figure (zplot)
# Draw the climate classes, and then add the cities and a frame
map <- zmap(
  as.matrix(region, wide = TRUE),
  coords = list(lat = yFromRow(region), lon = xFromCol(region)),
  projection = "mercator",
  coast = FALSE,
  graticule = FALSE,
  missing = "white"
) |>
  zlabels(label = "Köppen–Geiger climate classes") |>
  zclasses(classes[present], values = present, groups = key_rows[present]) |>
  zlayer(
    cities,
    site = "nameascii",
    fill = "#192636", colour = "white",
    size_mm = 1.9
  ) |>
  zframe(interval = 1, label_interval = 5, width_mm = 0.95)

# Add the titles
fig <- zfigure(
  map,
  title = "Climate regions of southern Africa",
  subtitle = "1991–2020    /    Mercator projection",
  caption = "Climate classes from Beck et al. (2023), 30 arc seconds     /     Selected cities from Natural Earth"
)

# Save the figure (width and height in mm)
zsave(fig, "southern-africa.png", width = 174, height = 183, dpi = 210)
