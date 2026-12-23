# zplot version 2.1.0.9036
# Four versions of the same map
# What do we gain or lose when we change the grid of our data? We compare the
# original temperatures with a finer grid, a smoothed field and a coarser grid.
# You need rzarr version 3.1.2.9008 or later.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr and select one day
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")
day <- zarr_sel(sst, time = "2019-11-15", method = "exact")

# The longitude and latitude of the original grid
grid <- zarr_coords(store, "sea_surface_temperature")

# A finer grid: add a point halfway between neighbours
add_midpoints <- function(x) {
  sort(c(x, head(x, -1) + diff(x) / 2))
}
fine <- zarr_regrid(
  day,
  add_midpoints(grid$lon), add_midpoints(grid$lat),
  method = "bilinear"
)

# A smoothed field: filter along the longitude and then the latitude
smooth <- day |>
  zarr_smooth(along = "lon", sigma = 1) |>
  zarr_smooth(along = "lat", sigma = 1)
# Smoothing fills some of the missing cells, so remove the estimates again
smooth <- zarr_where(day == day, smooth)

# A coarser grid: the mean of each block of 4 by 4 cells
block_centres <- function(x) {
  colMeans(matrix(x, nrow = 4))
}
coarse <- zarr_regrid(
  day,
  block_centres(grid$lon), block_centres(grid$lat),
  method = "area", na.rm = FALSE
)

# A function that draws one version
draw_map <- function(data, title) {
  zplot(
    data,
    cmap = "thermal",
    limits = c(16, 28),
    contours = 20
  ) |> zlabels(label = "Sea surface temperature (°C)", title = title)
}

# Draw the four maps with one colour scale
fig <- zfigure(
  draw_map(day, "a    Original grid"),
  draw_map(fine, "b    Bilinear interpolation"),
  draw_map(smooth, "c    Gaussian smoothing"),
  draw_map(coarse, "d    Area means"),
  ncol = 2,
  share = TRUE,
  title = "The Angola–Benguela front",
  subtitle = "Sea surface temperature on 15 November 2019",
  caption = "UK Met Office OSTIA     /     White lines mark 20 °C     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "regrid.png", width = 188, height = 207, dpi = 160)
