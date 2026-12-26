# zplot version 2.1.0.9037
# Two views of a coastal front
# Did the Angola–Benguela front move during November 2019? We draw the first and
# last days with the same colour scale and the same 20 °C contour. Two dates
# show a change in position, but they cannot show what happened on the days
# between.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
fig <- zplot(sst, at = list(time = as.list(as.Date(c("2019-11-01", "2019-11-30")))), ncol = 2, contours = 20, cmap = "thermal", limits = c(16, 28))

zsave(fig, "e084.png", 124, 96, dpi = 225)
