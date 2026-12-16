# zplot version 2.1.0.9010
# January sea surface temperature
# A map of the whole ocean, drawn from a NetCDF file that we download from NOAA.

# Load the package
library(zplot)

# Download the monthly means for 1991–2020 (only the first time)
if (!file.exists("ersst.nc")) {
  download.file(
    "https://psl.noaa.gov/thredds/fileServer/Datasets/noaa.ersst.v5/sst.mon.ltm.1991-2020.nc",
    destfile = "ersst.nc", mode = "wb"
  )
}

# Draw the map for the first month, which is January
world <- zmap(
  "ersst.nc",
  variable = "sst",
  index = list(time = 1),
  projection = "equalearth", # Areas are in the correct proportion
  cmap = "thermal",
  limits = c(-2, 32),
  label = "Sea surface temperature (°C)"
)

# Add the titles
fig <- zfigure(
  world,
  title = "January sea surface temperature",
  subtitle = "Monthly mean for 1991–2020",
  caption = "NOAA ERSST v5     /     Equal Earth projection     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "earth.png", width = 190, height = 138, dpi = 180)
