# zplot version 2.1.0.9001
# Ocean temperature by map, time and depth
# The same views as in the field explorer, with data from a NetCDF file. We
# select one position and a line off southern Africa.

# Load the packages
library(ncdf4)
library(zplot)

# Open the example data that come with rzarr
file <- rzarr::zarr_example_netcdf("profiles")
nc <- nc_open(file)

# Read the temperature (K), which has longitude, latitude, depth and time
temperature <- ncvar_get(nc, "temperature")
depth <- as.numeric(nc$dim$depth$vals)
nc_close(nc)

# All the months at the surface, and all the depths in January. zplot needs the
# latitude in the rows and the longitude in the columns.
series <- aperm(temperature[, , 1, ], c(2, 1, 3))
profiles <- aperm(temperature[, , , 1], c(2, 1, 3))

# Draw the first depth (5 m) and the first month (January 2020)
map <- zmap(
  file,
  variable = "temperature",
  index = list(depth = 1, time = 1),
  projection = "mercator",
  coast = FALSE,
  cmap = "thermal",
  label = "Temperature (K)"
)

# Combine the map with the time series and the profiles
session <- zexplore(
  map,
  series = series,
  time = seq(as.Date("2020-01-01"), by = "month", length.out = 12),
  profiles = profiles,
  depth = depth,
  source = "NetCDF",
  attribution = "NOAA GODAS via rzarr. January 2020 at 5 m. Depth in metres."
) |>
  # Draw a line between two positions (the last position is the station)
  zaction("vertex", x = 12.5, y = -33) |>
  zaction("vertex", x = 15.5, y = -31)

# Save the map and the other views (width and height in mm)
zsave(zviews(session), "linked-godas.png", width = 185, height = 162, dpi = 185)
