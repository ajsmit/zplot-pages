# zplot version 2.1.0.9035
# Temperature change over a fortnight
# Where did the sea warm or cool between 1 and 15 November 2019? We subtract the
# first date from the second. The contour at zero separates warming from
# cooling, and cells without a value on both dates are left empty.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
p <- zplot(sst, index = list(time = 1))
q <- zplot(sst, index = list(time = 15))
fig <- zplot(q$z - p$z, coords = list(lat = p$y, lon = p$x), cmap = "anomaly", limits = c(-5, 5), contours = 0) |>
  zlabels(label = "Change (°C)")

zsave(fig, "e086.png", 124, 96, dpi = 225)
