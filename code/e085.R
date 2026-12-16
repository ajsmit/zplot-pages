# zplot version 2.1.0.9008
# A section with a coverage gap
# We remove five days from an OSTIA time section to see how a gap should look.
# The hatching marks the missing days, so they cannot be confused with cold
# water. The original data are complete.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
p <- zplot(sst, index = list(lon = 30), cmap = "thermal")
p$z[, 11:15] <- NA
fig <- zmissing(p)

zsave(fig, "e085.png", 124, 96, dpi = 225)
