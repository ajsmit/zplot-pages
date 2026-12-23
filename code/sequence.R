# zplot version 2.1.0.9035
# The same region on three dates
# How did the Angola–Benguela front move during November 2019? zplot() draws
# one map for each date and uses the same colour scale in every panel.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

# Draw one panel for each date
fig <- zplot(
  sst,
  at = list(
    time = as.list(as.Date(c("2019-11-01", "2019-11-15", "2019-11-30"))),
    lon = c(10.5, 13.5), lat = c(-18.5, -15.5)
  ), # Select a smaller region
  ncol = 3,
  cmap = "thermal",
  limits = c(16, 28),
  contours = 20,
  titles = c("a    1 November", "b    15 November", "c    30 November")
) |>
  zlabels(
    title = "The Angola–Benguela front in November 2019",
    subtitle = "Daily sea surface temperature",
    caption = "UK Met Office OSTIA     /     White lines mark 20 °C     /     Grey indicates missing values"
  )

# Save the figure (width and height in mm)
zsave(fig, "sequence.png", width = 210, height = 119, dpi = 180)
