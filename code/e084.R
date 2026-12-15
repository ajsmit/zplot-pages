# Two views of a coastal front
# Compare the first and last days of November on a common scale with a single isotherm. The dates refer to the supplied OSTIA sample.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
fig <- zpanels(sst, "time", as.Date(c("2019-11-01", "2019-11-30")), ncol = 2, contours = 20, cmap = "thermal", limits = c(16, 28))

zsave(fig, "e084.png", 168, 121, dpi = 165)
