# zplot version 2.1.0.9012
# A section through the atmosphere
# How does the temperature of the air change with latitude and height? We follow
# the 30°W meridian from pole to pole in January and in July.

# Load the package
library(zplot)

# Download the monthly means for 1991–2020 (only the first time)
if (!file.exists("air.nc")) {
  download.file(
    "https://psl.noaa.gov/thredds/fileServer/Datasets/ncep.reanalysis.derived/pressure/air.mon.ltm.1991-2020.nc",
    destfile = "air.nc", mode = "wb"
  )
}

# A function that draws one month
draw_month <- function(month, title) {
  zplot(
    "air.nc",
    variable = "air",
    at = list(lon = 330), # 330°E is the same meridian as 30°W
    index = list(time = month),
    cmap = "thermal",
    limits = c(-95, 30),
    contours = c(-60, -40, -20, 0),
    label = "Air temperature (°C)",
    ylab = "Pressure (hPa)",
    title = title
  )
}

# Draw January and July
january <- draw_month(1, "a    January")
july <- draw_month(7, "b    July")

# Place the panels side by side with one colour scale
fig <- zfigure(
  january, july,
  ncol = 2,
  share = TRUE,
  title = "Air temperature along 30°W",
  subtitle = "Monthly means on pressure surfaces, 1991–2020",
  caption = "NCEP/NCAR Reanalysis     /     White contours at -60, -40, -20 and 0 °C"
)

# Save the figure (width and height in mm)
zsave(fig, "atmosphere.png", width = 210, height = 135, dpi = 180)
