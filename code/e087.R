# zplot version 2.1.0.9035
# Warm days per observed day
# What fraction of the days was warmer than 20 °C? For each cell, we divide the
# number of warm days by the number of days with data. Cells with fewer than 20
# days of data are excluded, since a fraction based on a few days is unreliable.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
cube <- simplify2array(lapply(1:30, function(i) zplot(sst, index = list(time = i))$z))
n <- apply(is.finite(cube), 1:2, sum)
p <- apply(cube > 20, 1:2, sum, na.rm = TRUE) / n
p[n < 20] <- NA
a <- zplot(sst, index = list(time = 1))
fig <- zplot(p, coords = list(lat = a$y, lon = a$x), limits = c(0, 1)) |>
  zlabels(label = "Fraction above 20 °C")

zsave(fig, "e087.png", 124, 96, dpi = 225)
