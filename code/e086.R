# Temperature change over a fortnight
# Use only cells with observations on both dates. Trace the zero contour to locate the boundary between warming and cooling.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
p <- zplot(sst, index = list(time = 1))
q <- zplot(sst, index = list(time = 15))
fig <- zplot(q$z - p$z, coords = list(lat = p$y, lon = p$x), cmap = "anomaly", limits = c(-5, 5), contours = 0, label = "Change (°C)")

zsave(fig, "e086.png", 168, 121, dpi = 165)
