# zplot version 2.1.0.9034
# A moving front on a map and through time
library(zplot)

# Open the Zarr store
# Open the example store
store <- rzarr::zarr_example(example = "ostia")
# Refer to the variable without reading the measurements
a <- rzarr::zarr_lazy(store, "sea_surface_temperature")

# Follow one meridian
# Check the longitude on one date
scale <- list(limits = c(16, 28), cmap = "thermal")
p <- zplot(a,
  at = list(time = "2019-11-15"), scales = scale,
  contours = 21
) |> zlabels(title = "15 November")
print(p$x[30])

# Keep the whole month
q <- zplot(a, index = list(lon = 30), scales = scale, contours = 21) |>
  zlabels(title = sprintf("Along %.3f°E", p$x[30]), xlab = "November 2019")

# Locate the section on the map
line <- zmark(p, rep(p$x[30], 2), range(p$y), "line",
  colour = "#182B43", linetype = "dashed"
)
fig <- zfigure(line, q, ncol = 2, share = TRUE, font = 9)


zsave(fig, "t07.png", 176, 115, dpi = 180)

# Compare all the latitudes along the meridian on 15 November in the two panels.
# Then repeat the comparison for 30 November.
# Compare the two panels on 15 November
stopifnot(identical(p$z[, 30], q$z[, 15]))
# Repeat for 30 November
last <- zplot(a, index = list(time = 30))
stopifnot(identical(last$z[, 30], q$z[, 30]))

# How does a projected map locate the meridian?
if (requireNamespace("sf", quietly = TRUE)) {
  projected <- zmap(p, projection = "mercator", coast = FALSE)
  route <- zmark(projected, rep(p$x[30], 2), range(p$y), "line",
    colour = "white", linetype = "dashed"
  )
  zsave(route, "lesson07-project.png", 154, 101, dpi = 215)
} else {
  message("For lesson07-project.png install sf.")
}
