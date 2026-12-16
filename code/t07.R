# zplot version 2.1.0.9012
# A moving front on a map and through time
library(zplot)

# Open the Zarr store
# Open the example store
store <- rzarr::zarr_example(example = "ostia")
# Refer to the variable without reading the measurements
a <- rzarr::zarr_lazy(store, "sea_surface_temperature")
# Select one day for the map
p <- zplot(a,
  at = list(time = "2019-11-15"), limits = c(16, 28),
  contours = 21, cmap = "thermal", title = "15 November"
)
# The longitude of column 30
print(p$x[30])

# Follow one meridian
# Fix the longitude and keep all the days
q <- zplot(a,
  index = list(lon = 30), limits = c(16, 28), contours = 21,
  title = "Along 11.475°E", cmap = "thermal", xlab = "November 2019"
)
# Mark the same longitude on the map
line <- zmark(p, rep(p$x[30], 2), range(p$y), "line", colour = "#182B43", lty = 2)
fig <- zfigure(line, q, ncol = 2, share = TRUE, font = 9)

zsave(fig, "t07.png", 176, 115, dpi = 180)

# Compare all the latitudes along the meridian on 15 November in the two panels.
# Then repeat the comparison for 30 November.
# Compare the two panels on 15 November
stopifnot(identical(p$z[, 30], q$z[, 15]))
# Repeat for 30 November
last <- zplot(a, index = list(time = 30))
stopifnot(identical(last$z[, 30], q$z[, 30]))
