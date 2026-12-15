# A winter departure at five metres
# Compare July potential temperature with the mean of twelve monthly fields. Each month receives equal weight and missing months invalidate a cell.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
a <- lapply(1:12, function(i) slice(i)$z)
p <- slice(7)
fig <- zplot(a[[7]] - Reduce("+", a) / 12, coords = list(lat = p$y, lon = p$x), cmap = "anomaly", limits = c(-5, 5), label = "July departure (K)")

zsave(fig, "e081.png", 168, 121, dpi = 165)
