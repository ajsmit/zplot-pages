# zplot version 2.1.0.9036
# An animation of a rainstorm
# A simulated storm moves east during 12 days. Dots mark more than 60 mm of rain.

# Load the package
library(zplot)

# The grid
lat <- seq(-32, -22, length.out = 84)
lon <- seq(16, 27, length.out = 96)

# A function that draws the rainfall on one day
draw_day <- function(day) {
  # The centre of the storm moves 0.6° east per day
  centre <- 18 + 0.6 * day
  rainfall <- outer(lat, lon, function(y, x) {
    95 * exp(-((y + 27 + sin(0.7 * x))^2 + (x - centre)^2) / 6)
  })

  zmap(
    rainfall,
    coords = list(lat = lat, lon = lon),
    projection = "mercator",
    coast = FALSE,
    graticule = FALSE,
    cmap = "Viridis",
    limits = c(0, 100)
  ) |>
    zlabels(label = "Rainfall (mm)") |>
    zstipple(function(z) z > 60, "Above 60 mm", colour = "white")
}

# Make one frame for each date
dates <- as.Date("2020-02-23") + 0:11
movie <- zmovie(draw_day, dates, title = "Simulated rainfall")

# Save the animation with three frames per second (width and height in mm)
zanimate(movie, "rain.png", fps = 3, width_mm = 110, height_mm = 122, dpi = 135)
