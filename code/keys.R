# zplot version 2.1.0.9034
# Colour scales for values beyond the limits
# Most of this simulated rainfall is light. A nonlinear scale uses more colours
# for the low values, and the triangles show values beyond the two limits.

# Load the package
library(zplot)

# The grid
lat <- seq(-32, -22, length.out = 84)
lon <- seq(16, 27, length.out = 96)

# Simulate the rainfall around one centre
rainfall <- outer(lat, lon, function(y, x) {
  95 * exp(-((y + 27 + sin(0.7 * x))^2 + (x - 19.8)^2) / 6)
})

# Draw the map with limits of 2 and 70 mm
map <- zmap(
  rainfall,
  coords = list(lat = lat, lon = lon),
  projection = "mercator",
  coast = FALSE,
  graticule = FALSE,
  cmap = "Viridis",
  limits = c(2, 70)
) |>
  zlabels(label = "Rainfall (mm)") |>
  zstipple(function(z) z > 60, "Above 60 mm", colour = "white") |>
  # Grey for values below the limits and red for values above the limits
  zscale(under = "#333333", over = "#B63F23") |>
  # Raise the values to a power of 0.4 before choosing the colours
  zscale(method = "power", parameter = 0.4)

# The same map with the colour scale on the right
map_right <- map
map_right$key <- "right"

# Place the two versions side by side
fig <- zlayout(
  "AB",
  A = zfigure(map, font = 8),
  B = zfigure(map_right, font = 8)
)

# Save the figure (width and height in mm)
zsave(fig, "keys.png", width = 190, height = 115, dpi = 180)
