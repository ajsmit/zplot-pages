# zplot version 2.1.0.9036
# Patterns on top of temperature bands
# Cross-hatching marks cold water and dots mark warm water. The same patterns
# appear in a section through time and on a map of one day.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

# The section: fix the longitude (the 30th column is at 11.475°E)
section <- zplot(
  sst,
  index = list(lon = 30),
  cmap = "thermal",
  bands = c(18:22, 24, 26), # The limits of the bands
  contours = c(19, 22),
  contour_labels = TRUE,
  contour_colour = c("white", "#243646")
) |> zlabels(title = "a    Along 11.475°E", xlab = "November 2019")

# The map: fix the day
map <- zplot(
  sst,
  at = list(time = "2019-11-15"),
  cmap = "thermal",
  bands = c(18:22, 24, 26),
  contours = c(19, 22),
  contour_labels = TRUE,
  contour_colour = c("white", "#243646")
) |> zlabels(title = "b    15 November")

# A function that marks the cold and the warm cells
add_patterns <- function(plot) {
  plot |>
    zhatch(
      function(z) z < 19,
      "Below 19 °C",
      colour = "white", cross = TRUE, spacing_mm = 2.8
    ) |>
    zstipple(
      function(z) z > 24,
      "Above 24 °C",
      colour = "#1B2431"
    )
}

# Add the patterns and place the panels side by side
fig <- zfigure(
  add_patterns(section), add_patterns(map),
  ncol = 2,
  share = TRUE,
  title = "Daily temperatures at the Angola–Benguela front",
  caption = "UK Met Office OSTIA     /     Patterns mark individual grid cells     /     Grey marks gaps in the contour surface"
)

# Save the figure (width and height in mm)
zsave(fig, "band-masks.png", width = 201, height = 146, dpi = 180)
