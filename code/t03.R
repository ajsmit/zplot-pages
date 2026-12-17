# zplot version 2.1.0.9019
# Maps and time series from one array
library(zplot)

# Simulate a moving patch
# Coordinates in km and days
y <- 0:20
x <- 0:30
day <- 1:15
# The patch on one day, as a matrix
patch <- function(d) {
  outer(y, x, function(y, x) exp(-((x - d - 5)^2 + (y - 10)^2) / 18))
}
# Repeat for every day and combine the matrices in an array
a <- sapply(day, patch, simplify = "array")
# Rows, columns and days
print(dim(a))

# Take two slices
# Name the dimensions in array order
xy <- list(y = y, x = x, time = day)
# A map: fix the day
p <- zplot(
  a,
  coords = xy,
  at = list(time = 6),
  title = "Day 6",
  aspect = "equal",
  label = "Signal",
  xlab = "East (km)",
  ylab = "North (km)"
)
# A time series: fix the north and east coordinates (km)
q <- zplot(
  a,
  coords = xy,
  at = list(y = 10, x = 11),
  type = "line",
  xlab = "Day",
  ylab = "Signal",
  title = "Fixed station"
)
fig <- zfigure(p, q, ncol = 2, font = 9)

zsave(fig, "t03.png", 176, 115, dpi = 180)

# On which day should the maximum reach a station 2 km farther east? Make your
# prediction first, then check it (and the shared value in the two panels) with
# the array.
# The two panels share one measurement (square brackets use positions)
stopifnot(p$z[11, 12] == q$y[6], q$y[6] == a[11, 12, 6])
# The day of the maximum, two columns farther east
print(which.max(a[11, 14, ]))

# Use zplot 2.1.0.9019 for the comparisons below.
if (all(c("panels_at", "panels_index") %in% names(formals(zplot)))) {
  # Where was the patch on three different days?
  signal_scale <- zplot_scales(cmap = "tide", limits = c(0, 1))
  maps <- zplot(
    a,
    panels_at = list(time = c(3, 6, 9)), coords = xy, ncol = 3,
    titles = c("Day 3", "Day 6", "Day 9"),
    xlab = "East (km)", ylab = "North (km)",
    label = "Signal", scales = signal_scale, aspect = "equal"
  )
  zsave(maps, "lesson03-days.png", 178, 70, dpi = 215)

  # When does the patch pass the fixed station?
  fig <- zfigure(maps, q, ncol = 2, font = 9)
  zsave(fig, "lesson03-grid.png", 176, 148, dpi = 215)

  # Follow the patch along a transect
  sections <- zplot(
    a,
    panels_index = list(y = c(11, 15)), coords = xy, ncol = 2,
    titles = c("10 km north", "14 km north"),
    xlab = "Day", ylab = "East (km)", label = "Signal",
    scales = signal_scale
  )
  zsave(sections, "lesson03-sections.png", 155, 98, dpi = 215)

  # When does the patch reach each station?
  row_series <- zplot(
    a,
    panels_at = list(x = c(8, 11, 14)), coords = xy, at = list(y = 10),
    titles = c("8 km east", "11 km east", "14 km east"),
    ncol = 1, share = "both", xlab = "Day", ylab = "Signal",
    reference = 0.5
  )
  zsave(row_series, "lesson03-row.png", 135, 140, dpi = 215)
  peaks <- vapply(row_series$panels, function(p) p$x[which.max(p$y)], numeric(1))
  stopifnot(all(peaks == c(3, 6, 9)))

  # Compare three tracks at two northings
  tracks <- zplot(
    a,
    coords = xy, at = list(x = c(10, 12)),
    panels_at = list(y = c(8, 10)), group = "x", nrow = 2,
    titles = c("8 km north", "10 km north"), xlab = "Day", ylab = "Signal"
  ) |>
    zgroups(c("10" = "#166D99", "11" = "#C3542F", "12" = "#17816D"),
      labels = c("10 km east", "11 km east", "12 km east")
    )
  zsave(tracks, "lesson03-grouped.png", 150, 112, dpi = 215)
  stopifnot(all(tracks$panels[[1]]$y[tracks$panels[[1]]$group == "11"] == a[9, 12, ]))

  # What if the stations lie on different rows?
  sites <- data.frame(
    station = c("West", "North", "East"),
    x = c(8, 11, 14), y = c(10, 14, 10)
  )
  colours <- c(West = "#126389", North = "#B94B29", East = "#157868")
  station_lines <- zplot_appearance(colour = colours)
  paired <- zplot(
    a,
    coords = xy, locations = sites, titles = "station",
    at = list(time = c(2, 12)), appearance = station_lines,
    ncol = 1, xlab = "Day", ylab = "Signal", reference = 0.5
  )
  zsave(paired, "lesson03-sites.png", 135, 140, dpi = 215)
  stopifnot(all(paired$panels[[2]]$y == a[15, 12, 2:12]))

  # Compare the three curves on one set of axes
  together <- zplot(
    a,
    coords = xy, locations = sites, titles = "station",
    at = list(time = c(2, 12)), appearance = station_lines,
    layout = "overlay", reference = 0.5,
    xlab = "Day", ylab = "Signal"
  )
  zsave(together, "lesson03-overlay.png", 138, 82, dpi = 215)

  # Does the choice of scale change the comparison?
  by_station <- zplot(
    a,
    coords = xy, locations = sites, titles = "station",
    at = list(time = c(2, 12)), appearance = station_lines,
    type = "scatter", share = "x", inner = TRUE, ncol = 1,
    xlab = "Day", ylab = "Signal"
  )
  zsave(by_station, "lesson03-scales.png", 135, 158, dpi = 215)

  # What happens if a station stops recording?
  water <- array(c(a, a / 2), dim = c(dim(a), 2))
  water[11, 9, 5:6, 2] <- NA
  water[15, 12, , 2] <- NA
  axes <- c(xy, list(depth = zcoord(c(0, 5), units = "m")))
  gaps <- zplot(
    water,
    coords = axes, locations = sites, titles = "station",
    index = list(depth = 2), share = "none", appearance = station_lines,
    ncol = 1, xlab = "Day", ylab = "Signal"
  )
  zsave(gaps, "lesson03-gaps.png", 135, 141, dpi = 215)
  stopifnot(identical(gaps$panels[[3]]$y, a[11, 15, ] / 2))

  # Compare profiles at the same depths
  depth <- c(0, 5, 10, 20, 35, 50, 75, 100)
  temp <- cbind(
    12 + 8 * exp(-depth / 18),
    12 + 8 * exp(-depth / 45)
  )
  profiles <- zplot(
    temp,
    panels_at = list(station = c(1, 2)),
    coords = list(depth = zcoord(depth, units = "m"), station = 1:2),
    titles = c("Inshore", "Offshore"), share = "y",
    xlab = "Temperature (°C)", reference = 16
  )
  zsave(profiles, "lesson03-profiles.png", 145, 105, dpi = 215)

  # Try the same comparison at the Angola–Benguela front
  if (requireNamespace("rzarr", quietly = TRUE)) {
    store <- rzarr::zarr_example(example = "ostia")
    sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
    november <- as.Date(c("2019-11-01", "2019-11-30"))
    latitudes <- c(-16.025, -17.025, -18.025)
    temperature <- zplot_annotations(ylab = "SST (°C)", reference = 20)
    rows <- zplot_layout(ncol = 1, share = "both")
    meridian <- zplot(
      sst,
      panels_at = list(lat = latitudes),
      at = list(lon = 11.025, time = november),
      layout = rows, annotations = temperature
    )
    zsave(meridian, "lesson03-meridian.png", 142, 147, dpi = 215)
  } else {
    message("For lesson03-meridian.png install rzarr.")
  }

  # Move two stations closer to the coast
  if (requireNamespace("rzarr", quietly = TRUE)) {
    coastal <- data.frame(
      site = c("Northern", "Central", "Southern"),
      lon = c(11.025, 11.525, 11.775), lat = latitudes
    )
    coast_series <- zplot(
      sst,
      locations = coastal, titles = "site",
      at = list(time = november), layout = rows, annotations = temperature
    )
    zsave(coast_series, "lesson03-coast.png", 142, 147, dpi = 215)
    print(coast_series$panels[[2]]$selection)
    stopifnot(
      identical(meridian$panels[[1]]$y, coast_series$panels[[1]]$y),
      all(vapply(coast_series$panels, function(p) length(p$x), integer(1)) == 30)
    )
  } else {
    message("For lesson03-coast.png install rzarr.")
  }

  # Which grid cells did we sample?
  if (requireNamespace("rzarr", quietly = TRUE) && requireNamespace("sf", quietly = TRUE) && requireNamespace("maps", quietly = TRUE)) {
    survey <- coastal
    survey$lon[2] <- survey$lon[2] + 0.01
    comparison <- zplot(
      sst,
      locations = survey, at = list(time = november),
      sampling = zplot_sampling(tolerance = 0.02),
      layout = zplot_layout(mode = "overlay", locator = TRUE),
      annotations = temperature
    )
    zsave(comparison, "lesson03-locator.png", 180, 105, dpi = 215)
    curves <- comparison$panels[[1]]
    stopifnot(identical(
      curves$y[curves$group == "Central"],
      coast_series$panels[[2]]$y
    ))
  } else {
    message("For lesson03-locator.png install rzarr, sf, maps.")
  }

  # Give the stations a wider geographical context
  if (requireNamespace("rzarr", quietly = TRUE) && requireNamespace("sf", quietly = TRUE) && requireNamespace("maps", quietly = TRUE)) {
    region <- zbasemap(
      projection = "mercator", extent = c(8, 16, -20, -14),
      title = "Angola and Namibia"
    )
    regional <- zplot(
      sst,
      locations = coastal, locator = region, ncol = 2,
      ylab = "SST (°C)", reference = c(18, 20)
    )
    zsave(regional, "lesson03-region.png", 175, 134, dpi = 215)
    stopifnot(identical(
      regional$panels[[2]]$x,
      coast_series$panels[[2]]$x
    ))
  } else {
    message("For lesson03-region.png install rzarr, sf, maps.")
  }
} else {
  message("For the extra comparisons, use zplot 2.1.0.9019 linked in Lesson 3.")
}
