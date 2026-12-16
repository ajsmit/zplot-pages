# zplot version 2.1.0.9003
# Monthly temperature at three longitudes and two depths
# The NOAA GODAS example supplied with rzarr includes all twelve months of 2020.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
store <- rzarr::zarr_from_netcdf(file, tempfile(), "temperature", format = 3)
temp <- rzarr::zarr_lazy(store, "temperature")
dates <- as.Date(c("2020-01-01", "2020-04-01", "2020-07-01", "2020-10-01"))

# The longitude interval includes its two endpoints and the cell at 13.5°E.
fig <- zplot(
  temp,
  group = "lon",
  at = list(lat = znear(-34.17, .01), lon = c(12.5, 14.5)),
  panels_at = list(depth = c(5, 55)), ncol = "auto",
  title = "Monthly temperature", xlab = "2020", ylab = "Temperature (K)"
) |>
  zgroups(c("12.5" = "#166D99", "13.5" = "#C3542F", "14.5" = "#17816D"),
    labels = c("12.5°E", "13.5°E", "14.5°E")
  ) |>
  zaxes(xticks = dates, xlabels = month.abb[c(1, 4, 7, 10)])

proof <- zsave(fig, "depth-records.png", 176, 91, dpi = 225, layout_report = TRUE)
stopifnot(proof$guides$shared)
print(proof$arrangements)
