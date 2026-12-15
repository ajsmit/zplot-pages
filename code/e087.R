# Warm days per observed day
# Divide the number of days above 20 °C by the number of valid days. Exclude cells with fewer than twenty observations.
library(zplot)
store <- rzarr::zarr_example(example = "ostia")
sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
cube <- simplify2array(lapply(1:30, function(i) zplot(sst, index = list(time = i))$z))
n <- apply(is.finite(cube), 1:2, sum)
p <- apply(cube > 20, 1:2, sum, na.rm = TRUE) / n
p[n < 20] <- NA
a <- zplot(sst, index = list(time = 1))
fig <- zplot(p, coords = list(lat = a$y, lon = a$x), limits = c(0, 1), label = "Fraction above 20 °C")

zsave(fig, "e087.png", 168, 121, dpi = 165)
