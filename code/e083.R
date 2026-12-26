# zplot version 2.1.0.9037
# A time–depth section
# How does the temperature of the water column change during the year? We select
# one position in the ocean and keep depth and time. Follow the 290 K contour
# from month to month to see when the warm layer is at its deepest.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
fig <- zplot(file, variable = "temperature", index = list(lon = 2, lat = 3), contours = c(285, 290), contour_labels = TRUE, cmap = "thermal") |>
  zlabels(label = "Potential temperature (K)")

zsave(fig, "e083.png", 124, 96, dpi = 225)
