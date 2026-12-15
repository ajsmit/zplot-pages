# A Zarr slice through a moving front
library(zplot)

# Open the example store
store <- rzarr::zarr_example(example = "ostia")
a <- rzarr::zarr_lazy(store, "sea_surface_temperature")
p <- zplot(a,
  at = list(time = "2019-11-15"), limits = c(16, 28),
  contours = 21, cmap = "thermal", title = "15 November"
)
print(p$x[30])

# Follow one meridian
q <- zplot(a,
  index = list(lon = 30), limits = c(16, 28), contours = 21,
  title = "Along 11.475°E", cmap = "thermal", xlab = "November 2019"
)
line <- zmark(p, rep(p$x[30], 2), range(p$y), "line", colour = "#182B43", lty = 2)
fig <- zfigure(line, q, ncol = 2, share = TRUE, font = 9)

zsave(fig, "t07.png", 176, 115, dpi = 180)

# Check the full latitude vector on 15 November. Repeat the test for a different day, keeping the meridian fixed.
stopifnot(identical(p$z[, 30], q$z[, 15]))
last <- zplot(a, index = list(time = 30))
stopifnot(identical(last$z[, 30], q$z[, 30]))
