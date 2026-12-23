# zplot version 2.1.0.9035
# A curved survey beside a map of currents
# Not every survey follows the lines of longitude and latitude. The measurements
# and the currents off South Africa are simulated.

# Load the package
library(zplot)

# Download the land, the rivers and the coastline (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "rivers", "coast"),
  download = TRUE
)

# Both maps have the same extent (west, east, south and north)
extent <- c(14, 25, -37.5, -31.5)

# ---- a. The survey ----

# The corners of the cells: 13 rows and 12 columns on a curved grid
row <- 0:12
column <- 0:11
lon <- outer(row, column, function(i, j) 13 + 0.72 * j + 0.28 * i + 0.18 * sin(i / 3))
lat <- outer(row, column, function(i, j) -37.9 + 0.52 * i + 0.16 * sin(0.6 * j))

# Simulate one value for each cell, and remove the strips without samples
anomaly <- outer(1:12, 1:11, function(i, j) sin((i - j) / 4) + 0.3 * cos(j))
anomaly[, 4:5] <- NA
anomaly[1:6, 10] <- NA

# Draw the cells, and then add the missing strips, the land and a scale bar
survey <- zmesh(
  anomaly, lon, lat,
  projection = "mercator",
  extent = extent,
  cmap = "anomaly",
  limits = c(-1.3, 1.3),
  missing = "white"
) |>
  zlabels(label = "Simulated anomaly", title = "a    Oblique survey grid") |>
  zmissing(spacing_mm = 2.1, width_mm = 0.11) |>
  zearth(natural_earth) |>
  zcartography(
    frame = TRUE, labels = "none", north = "true",
    scale_km = 100, at = c(15, -36.1)
  )

# ---- b. The currents ----

# A regular grid
x <- seq(13, 26, length.out = 47)
y <- seq(-38, -31, length.out = 33)

# Simulate the eastward (u) and northward (v) components in m/s
u <- outer(y, x, function(y, x) -0.7 + 0.6 * cos(2 * (y + 35.7)) + 0.25 * sin(x))
v <- outer(y, x, function(y, x) 0.28 * sin(2 * x) + 0.25 * cos(y))
speed <- sqrt(u^2 + v^2)

# Draw the speed as colours and the direction as arrows
currents <- zmap(
  speed,
  coords = list(lat = y, lon = x),
  projection = "mercator",
  extent = extent,
  coast = FALSE,
  graticule = FALSE,
  cmap = "tide",
  interpolate = "bilinear"
) |>
  zlabels(label = "Simulated speed (m/s)", title = "b    Current speed and direction") |>
  zvectors(u, v, spacing_mm = 5.5, length_mm = 3.5, colour = "#FFFFFFE8") |>
  zearth(natural_earth) |>
  zframe(interval = 1, label_interval = 2, width_mm = 0.8)

# ---- Combine the panels ----

fig <- zfigure(
  survey, currents,
  ncol = 2,
  font = 9,
  title = "South African shelf waters",
  subtitle = "Simulated survey coverage and velocity    /    Mercator projection",
  caption = "Natural Earth coastline, rivers and land at 1:10 million. Cross-hatching marks unsampled cells."
)

# Save the figure (width and height in mm)
zsave(fig, "swath.png", width = 185, height = 119, dpi = 190)
