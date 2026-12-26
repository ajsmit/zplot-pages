# zplot version 2.1.0.9037
# The elevation and slope of a volcano
# Where is Maunga Whau in Auckland steepest? We draw the elevation, and then
# calculate the slope from the same grid.

# Load the package
library(zplot)

# Turn the matrix so that north is at the top and east is on the right
elevation <- volcano[, ncol(volcano):1]

# The rows and columns are 10 m apart
northing <- 10 * (seq_len(nrow(elevation)) - 1)
easting <- 10 * (seq_len(ncol(elevation)) - 1)

# Draw the elevation
height <- zplot(
  elevation,
  coords = list(northing = northing, easting = easting),
  x = "easting",
  aspect = "equal",
  interpolate = "cubic",
  cmap = c("#264E4A", "#619079", "#AFBF90", "#ECD6A3", "#BE835B", "#844B3C"),
  contours = seq(100, 190, by = 5),
  index_contours = seq(100, 180, by = 20), # Thicker lines every 20 m
  contour_colour = "#122D34B5",
  contour_size = 7,
  contour_width_mm = 0.11112,
  index_width_mm = 0.23813
) |>
  zdeclare(units = "m") |>
  zlabels(
    label = "Elevation (m)",
    xlab = "Easting (m)",
    ylab = "Northing (m)",
    title = "a    Elevation"
  ) |>
  # Repeat the labels along the contours
  zrelief(repeat_mm = 52)

# Calculate the slope
slope <- zterrain(height, "slope")
slope$title <- "b    Slope"
slope$palette <- hcl.colors(256, "YlOrRd", rev = TRUE)

# Place the panels side by side
fig <- zfigure(
  height, slope,
  ncol = 2,
  font = 9,
  title = "Topography of Maunga Whau",
  subtitle = "Auckland, New Zealand    /    Local grid coordinates",
  caption = "Source: R volcano data on a 10 m grid. Contours every 5 m with 20 m index contours."
)

# Save the figure (width and height in mm)
zsave(fig, "terrain.png", width = 180, height = 158, dpi = 190)
