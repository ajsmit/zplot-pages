# zplot version 2.1.0.9033
# Ocean temperature by map, time and depth
# The same views as in the field explorer, with data from a NetCDF file. We
# select one position and a line off southern Africa.

library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
field <- zplot(file,
  variable = "temperature", index = list(depth = 1, time = 1),
  cmap = "thermal"
) |> zlabels(label = "Temperature (K)", title = "January 2020 at 5 m")
map <- zmap(field, projection = "mercator", coast = FALSE)
session <- zexplore(map,
  data = file, source = "NetCDF",
  attribution = "NOAA GODAS via rzarr"
) |>
  zaction("vertex", x = 12.5, y = -33) |>
  zaction("vertex", x = 15.5, y = -31)

# Inspect the same variable along an oblique route through the depth levels.
section <- ztransect(file, c(12.5, 13.5, 14.5, 15.5), c(-33, -32.5, -32, -31),
  variable = "temperature", index = list(time = 1)
)
print(section$transect)

# Save the map and the other views (width and height in mm)
zsave(zviews(session), "linked-godas.png", width = 185, height = 162, dpi = 185)
