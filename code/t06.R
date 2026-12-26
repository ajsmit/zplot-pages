# zplot version 2.1.0.9038
# Depth sections from a NetCDF file
library(zplot)

# Inspect the file before you plot
# Find the example file and open it
f <- rzarr::zarr_example_netcdf("profiles")
nc <- ncdf4::nc_open(f)
# Print the first values of each dimension
print(lapply(nc$dim, function(d) head(d$vals)))
# Check the unit of temperature
print(nc$var$temperature$units)
# Keep the second longitude, then close the file
lon <- nc$dim$lon$vals[2]
ncdf4::nc_close(nc)

# Keep latitude and depth
# Check the selection
print(lon)
zinspect(f, variable = "temperature", index = list(lon = 2, time = 1))

# Draw a section at one longitude
section <- function(month) {
  zplot(f,
    variable = "temperature", index = list(lon = 2, time = month),
    cmap = "tide"
  ) |>
    zlabels(label = "Potential temperature (K)") |>
    zisolines(levels = c(285, 288, 290), labels = TRUE)
}
jan <- section(1) |> zlabels(title = "January 2020")
print(jan)

# Compare months
jul <- section(7) |> zlabels(title = "July 2020")
fig <- zfigure(jan, jul, ncol = 2, share = TRUE, font = 9)


zsave(fig, "t06.png", 176, 115, dpi = 180)

# Select the same longitude by its coordinate instead of its position. Do the
# two methods return identical values for January?
# Select the longitude by its coordinate
p <- zplot(f, variable = "temperature", at = list(lon = lon), index = list(time = 1))
# Compare with the January section above
stopifnot(identical(p$z, jan$z))
print(lon)
