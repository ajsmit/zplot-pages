# zplot version 2.1.0.9033
# The California coast on one day
# How do measurements from buoys compare with a satellite product? We combine
# both sources for 23 July 2021. The currents in panel (e) are simulated.

# Load the packages
library(ncdf4)
library(sf)
library(rnaturalearth)
library(zplot)

# Prepare the data (base R)
# ---- The buoys ----

# The positions of seven NDBC buoys
buoys <- data.frame(
  id = c(46012, 46013, 46014, 46022, 46026, 46028, 46042),
  lat = c(37.356, 38.235, 39.225, 40.716, 37.750, 35.763, 36.787),
  lon = -c(122.881, 123.317, 123.980, 124.540, 122.838, 121.900, 122.408)
)

# A function that downloads the measurements of one buoy for 2021
read_buoy <- function(id) {
  url <- paste0("https://www.ndbc.noaa.gov/data/historical/stdmet/", id, "h2021.txt.gz")
  file <- tempfile(fileext = ".txt.gz")
  download.file(url, destfile = file, mode = "wb")
  # Skip the two header lines and name the columns that we need
  columns <- read.table(file, skip = 2)
  data.frame(
    id = id,
    month = columns$V2, day = columns$V3,
    wind_from = columns$V6, wind_speed = columns$V7, temperature = columns$V15
  )
}

# Read all the buoys and keep the measurements of 23 July
records <- do.call(rbind, lapply(buoys$id, read_buoy))
records <- records[records$month == 7 & records$day == 23, ]

# The files use 99 and 999 for missing measurements
records$wind_from[records$wind_from == 999] <- NA
records$wind_speed[records$wind_speed == 99] <- NA
records$temperature[records$temperature == 999] <- NA

# Separate the wind into eastward (u) and northward (v) components
records$u <- -records$wind_speed * sin(records$wind_from * pi / 180)
records$v <- -records$wind_speed * cos(records$wind_from * pi / 180)

# Calculate the daily means
daily <- aggregate(
  records[c("temperature", "u", "v")],
  by = list(id = records$id),
  FUN = mean, na.rm = TRUE
)

# Add the daily means to the positions. merge() sorts the rows by id, and the
# buoys are already in that order.
buoys <- merge(buoys, daily, by = "id", all.x = TRUE)
buoys$speed <- sqrt(buoys$u^2 + buoys$v^2)

# ---- The satellite product ----

# Download the NOAA sea surface temperature (only the first time)
if (!file.exists("oisst.nc")) {
  download.file(
    "https://www.ncei.noaa.gov/data/sea-surface-temperature-optimum-interpolation/v2.1/access/avhrr/202107/oisst-avhrr-v02r01.20210723.nc",
    destfile = "oisst.nc", mode = "wb"
  )
}
nc <- nc_open("oisst.nc")

# Find the rows and columns on our map (the file has longitudes from 0 to 360)
lon <- nc$dim$lon$vals - 360
lat <- nc$dim$lat$vals
column <- which(lon > -128 & lon < -120)
row <- which(lat > 35 & lat < 42)

# A function that reads one variable, with the latitude in the rows
read_field <- function(name) {
  t(ncvar_get(nc, name)[column, row])
}
sst <- read_field("sst")
anomaly <- read_field("anom")
error <- read_field("err")
nc_close(nc)

# The coordinates of the cells that we selected
lon <- lon[column]
lat <- lat[row]

# ---- The sea within 100 km of the coast ----

# Download the coastline and keep the part around our map
coastline <- ne_download(scale = 10, type = "coastline", category = "physical") |>
  st_crop(xmin = -130, xmax = -118, ymin = 33, ymax = 44)

# Find the cells that are near the coastline
cells <- expand.grid(lat = lat, lon = lon) |>
  st_as_sf(coords = c("lon", "lat"), crs = 4326)
near <- st_is_within_distance(cells, st_union(coastline), dist = 100000, sparse = FALSE)

# Remove the temperatures of the other cells
coastal_sst <- sst
coastal_sst[!near] <- NA

# ---- Simulated currents ----

# The eastward (u) and northward (v) components in m/s
u <- outer(lat, lon, function(y, x) 0.18 * sin(2 * y) * cos(2 * x))
v <- outer(lat, lon, function(y, x) -0.22 - 0.18 * cos(2 * y) * sin(2 * x))

# Remove the currents on land
u[is.na(sst)] <- NA
v[is.na(sst)] <- NA

# Draw the figure (zplot)
# ---- The maps ----

# Download the land, the coastline and the rivers (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast", "rivers"),
  download = TRUE
)

# A function that draws one field
draw_map <- function(values, title, label, palette, limits = NULL, sides = character()) {
  zmap(
    values,
    coords = list(lat = lat, lon = lon),
    projection = "mercator",
    extent = c(-128, -120, 35, 42), # West, east, south and north
    coast = FALSE,
    graticule = FALSE,
    key = "right",
    missing = "white",
    cmap = palette,
    limits = limits
  ) |>
    zlabels(label = label, title = title) |>
    zearth(
      natural_earth,
      colours = c(land = "#F2EFDA", coast = "#283739", rivers = "#77ACC6"),
      width_mm = c(coast = 0.14, rivers = 0.105),
      key = FALSE
    ) |>
    zframe(
      style = "plain",
      interval = 1,
      label_interval = c(2, 1), # Longitude and latitude
      grid = TRUE,
      sides = sides # The sides that have labels
    )
}

# A function that adds the buoys, coloured with the scale of the map
add_buoys <- function(map, value) {
  measured <- !is.na(value)
  # Find the position of each value in the 256 colours of the palette
  position <- (value[measured] - map$limits[1]) / diff(map$limits)
  zmark(
    map, buoys$lon[measured], buoys$lat[measured],
    fill = map$palette[1 + round(255 * position)],
    size_mm = 2.5, width_mm = 0.18
  )
}

# The first and the third map have no field, only buoys
empty <- matrix(NA_real_, length(lat), length(lon))

# Water temperature at the buoys
a <- draw_map(empty, "(a) Buoys", "Water (°C)", "thermal", c(10, 19), "left") |>
  add_buoys(buoys$temperature)

# Satellite temperature near the coast
b <- draw_map(coastal_sst, "(b) Within 100 km", "SST (°C)", "thermal", c(10, 19))

# Wind speed and direction at the buoys
c <- draw_map(empty, "(c) Buoy wind", "Wind (m/s)", "Viridis", c(0, 12)) |>
  add_buoys(buoys$speed) |>
  zvectors(
    buoys$u, buoys$v, buoys$lon, buoys$lat,
    reference = 10, length_mm = 5, spacing_mm = 0
  )

# The difference from the long-term mean
d <- draw_map(
  anomaly, "(d) SST anomaly", "Anomaly (°C)", "anomaly", c(-4, 4),
  sides = c("bottom", "left")
)

# Speed and direction of the simulated currents
e <- draw_map(
  sqrt(u^2 + v^2), "(e) Simulated flow", "Speed (m/s)", "tide", c(0, 0.45),
  sides = "bottom"
) |>
  zvectors(u, v, reference = 0.4, length_mm = 3.1, spacing_mm = 3.4, colour = "white")

# The estimated error of the satellite product
f <- draw_map(error, "(f) SST error", "Error (°C)", "Viridis", sides = "bottom")

# ---- Combine the panels ----

fig <- zfigure(
  a, b, c, d, e, f,
  ncol = 3,
  font = 7.4,
  title = "California coast    /    23 July 2021",
  subtitle = "Daily mean buoy observations and NOAA sea surface temperature (SST). Panel (e) shows simulated currents.",
  caption = "NOAA NDBC and OISST v2.1    /    Natural Earth land and rivers    /    Mercator projection"
)

# Save the figure (width and height in mm)
zsave(fig, "coastal07.png", width = 187, height = 143, dpi = 260)
