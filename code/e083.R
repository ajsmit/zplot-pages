# A time–depth section
# Select one geographic position in the four-dimensional array. A common colour scale follows the vertical structure across months.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
fig <- zplot(file, variable = "temperature", index = list(lon = 2, lat = 3), contours = c(285, 290), contour_labels = TRUE, cmap = "thermal", label = "Potential temperature (K)")

zsave(fig, "e083.png", 168, 121, dpi = 165)
