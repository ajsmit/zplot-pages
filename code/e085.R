# A section with a coverage gap
# Select one longitude, remove five dates and mark the gap. Hatching distinguishes unavailable observations from cold water.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
p <- zplot(sst, index = list(lon = 30), cmap = "thermal")
p$z[, 11:15] <- NA
fig <- zmissing(p)

zsave(fig, "e085.png", 168, 121, dpi = 165)
