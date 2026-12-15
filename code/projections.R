# Two projections of the same data
# A projection that suits southern Africa does not suit the Southern Ocean. We
# draw January temperatures once, and then project the result in two ways.

# Load the package
library(zplot)

# Download the monthly means for 1991–2020 (only the first time)
if (!file.exists("ersst.nc")) {
  download.file(
    "https://psl.noaa.gov/thredds/fileServer/Datasets/noaa.ersst.v5/sst.mon.ltm.1991-2020.nc",
    destfile = "ersst.nc", mode = "wb"
  )
}

# Select January and choose the colours and contours
january <- zplot(
  "ersst.nc",
  variable = "sst",
  index = list(time = 1),
  cmap = "thermal",
  limits = c(-2, 28),
  interpolate = "bilinear",
  missing = "#E4E9EC",
  contours = c(5, 15, 25),
  contour_labels = TRUE,
  contour_colour = c("white", "#1A3B4C", "white"),
  label = "Sea surface temperature (°C)"
)

# Southern Africa (the extent gives west, east, south and north)
region <- zmap(january, projection = "lambert", extent = c(-6, 54, -57, -15))
region$title <- "a    Southern Africa"

# The Southern Ocean, seen from above the South Pole
polar <- zmap(
  january,
  projection = "south_polar",
  extent = c(-180, 180, -89, -39),
  central_longitude = 20
)
polar$title <- "b    Southern Ocean"

# Place the panels side by side with one colour scale
fig <- zfigure(
  region, polar,
  ncol = 2,
  share = TRUE,
  title = "January sea surface temperature",
  subtitle = "1991–2020 climatology    /    Lambert conformal conic and south polar stereographic",
  caption = "NOAA ERSST v5     /     Bilinear display of the 2° grid     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "projections.png", width = 210, height = 155, dpi = 180)
