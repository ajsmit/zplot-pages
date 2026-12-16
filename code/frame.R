# zplot version 2.1.0.9005
# A map with an alternating frame
# January sea surface temperature around Australia. The land covers the coarse
# edge of the temperature grid, and the frame shows the longitude and latitude.

# Load the packages
library(zplot)
library(rnaturalearth)

# Download the monthly means for 1991–2020 (only the first time)
if (!file.exists("ersst.nc")) {
  download.file(
    "https://psl.noaa.gov/thredds/fileServer/Datasets/noaa.ersst.v5/sst.mon.ltm.1991-2020.nc",
    destfile = "ersst.nc", mode = "wb"
  )
}

# The land (a scale of 10 is the most detailed and needs rnaturalearthhires)
land <- ne_countries(
  scale = 10,
  country = c("Australia", "Papua New Guinea"),
  returnclass = "sf"
)

# Draw January, and then add the land and the frame
map <- zmap(
  "ersst.nc",
  variable = "sst",
  index = list(time = 1),
  projection = "mercator",
  extent = c(110, 160, -46, -10), # West, east, south and north
  coast = FALSE,
  graticule = FALSE,
  cmap = "thermal",
  limits = c(12, 32),
  interpolate = "bilinear",
  contours = c(16, 21, 26, 29),
  contour_labels = TRUE,
  contour_colour = c("white", "#102E3D", "#102E3D", "white"),
  label = "Sea surface temperature (°C)"
) |>
  zlayer(land, fill = "#FFF3D3", colour = "#36352E", width_mm = 0.15) |>
  # The frame changes colour every 2° and has a label every 10°
  zframe(interval = 2, label_interval = 10, width_mm = 1.65)

# Add the titles
fig <- zfigure(
  map,
  title = "January sea surface temperature around Australia",
  subtitle = "1991–2020 climatology    /    Mercator projection",
  caption = "NOAA ERSST v5, bilinear display     /     Grey marks missing values     /     Natural Earth, 1:10 million"
)

# Save the figure (width and height in mm)
zsave(fig, "frame.png", width = 179, height = 181, dpi = 180)
