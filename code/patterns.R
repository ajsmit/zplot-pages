# zplot version 2.1.0.9037
# Dots and lines that mark a condition
# Where is the water 24 °C or warmer, and where is it below 19 °C? Patterns show
# the answer without hiding the colours.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

# The map: fix the day
map <- zplot(
  sst,
  at = list(time = "2019-11-15"),
  cmap = "thermal",
  limits = c(16, 28),
  contours = 21,
  contour_labels = TRUE
) |> zlabels(title = "a    15 November 2019")

# The section: fix the longitude (the 30th column is at 11.475°E)
section <- zplot(
  sst,
  index = list(lon = 30),
  cmap = "thermal",
  limits = c(16, 28),
  contours = 21,
  contour_labels = TRUE
) |> zlabels(title = "b    Along 11.475°E", xlab = "November 2019")

# A function that marks the warm and the cold cells
add_patterns <- function(plot) {
  plot |>
    # Dots on warm water
    zstipple(
      function(z) z >= 24,
      "24 °C or warmer",
      spacing_mm = 1.8, diameter_mm = 0.42
    ) |>
    # Lines on cold water
    zhatch(
      function(z) z < 19,
      "Below 19 °C",
      colour = "white", spacing_mm = 2.1, width_mm = 0.18, angle = 45, alpha = 0.9
    )
}

# Add the patterns and place the panels side by side
fig <- zfigure(
  add_patterns(map), add_patterns(section),
  ncol = 2,
  share = TRUE,
  title = "Sea surface temperature at the Angola–Benguela front",
  subtitle = "Daily fields in November 2019",
  caption = "UK Met Office OSTIA     /     White contours mark 21 °C     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "patterns.png", width = 210, height = 142, dpi = 180)
