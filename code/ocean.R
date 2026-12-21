# zplot version 2.1.0.9033
# A map and a section from the same data
# The Angola–Benguela front in November 2019. The map shows one day, and the
# section shows how the temperature along one longitude changed during the month.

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
  contours = 20, # The 20 °C contour marks the front
  contour_labels = TRUE
) |> zlabels(title = "a    15 November 2019")

# The section: fix the longitude (the 30th column is at 11.475°E)
section <- zplot(
  sst,
  index = list(lon = 30),
  cmap = "thermal",
  contours = 20,
  contour_labels = TRUE
) |> zlabels(title = "b    Along 11.475°E", xlab = "November 2019")

# Place the panels side by side with one colour scale
fig <- zfigure(
  map, section,
  ncol = 2,
  share = TRUE,
  title = "Angola–Benguela front",
  subtitle = "Daily sea surface temperature in November 2019",
  caption = "UK Met Office OSTIA     /     White lines mark 20 °C     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "ocean.png", width = 210, height = 133, dpi = 180)
