# zplot version 2.1.0.9033
# A winter departure at five metres
# How different is July from the average month in 2020? We calculate the mean of
# the 12 monthly fields at a depth of 5 m and subtract it from July. The months
# have equal weights, although they differ in length. A cell with any missing
# month stays empty.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
a <- lapply(1:12, function(i) slice(i)$z)
p <- slice(7)
fig <- zplot(a[[7]] - Reduce("+", a) / 12, coords = list(lat = p$y, lon = p$x), cmap = "anomaly", limits = c(-5, 5)) |>
  zlabels(label = "July departure (K)")

zsave(fig, "e081.png", 124, 96, dpi = 225)
