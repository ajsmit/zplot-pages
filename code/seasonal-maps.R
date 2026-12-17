# zplot version 2.1.0.9017
# Temperature at 5 m in the south-east Atlantic
# Both maps use the same limits. Use the layout report to check the shared bar.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
dates <- as.Date(c("2020-01-01", "2020-07-01"))
fig <- zplot(
  file,
  variable = "temperature", at = list(depth = 5),
  panels_at = list(time = dates), titles = c("January", "July"),
  nrow = 1, share = "auto", limits = c(284, 296), cmap = "thermal",
  label = "Temperature at 5 m (K)"
) |>
  zaxes(xticks = c(13, 15, 17), xlabels = paste0(c(13, 15, 17), "°E"))
proof <- zsave(fig, "seasonal-maps.png",
  width = 105, height = "auto",
  dpi = 270, layout_report = TRUE
)
print(proof$heights)
stopifnot(proof$guides$shared)
