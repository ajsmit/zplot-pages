# zplot version 2.1.0.9038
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
# Fix the day
xy <- list(y = y, x = x, time = day)
p <- zplot(a, coords = xy, at = list(time = 6), aspect = "equal") |>
  zlabels(title = "Day 6", label = "Signal", xlab = "East (km)", ylab = "North (km)")
print(p)

# Fix a station
q <- zplot(a, coords = xy, at = list(y = 10, x = 11), type = "line") |>
  zlabels(xlab = "Day", ylab = "Signal", title = "Fixed station")
print(q)

# Find the same observation twice
map <- zmark(p, 11, 10, fill = "white", size_mm = 3)
record <- zreference(q, vertical = 6)
fig <- zfigure(map, record, ncol = 2, font = 9)


zsave(fig, "t03.png", 176, 115, dpi = 180)

# On which day should the maximum reach a station 2 km farther east? Make your
# prediction first, then check it (and the shared value in the two panels) with
# the array.
# The two panels share one measurement (square brackets use positions)
stopifnot(p$z[11, 12] == q$y[6], q$y[6] == a[11, 12, 6])
# The day of the maximum, two columns farther east
print(which.max(a[11, 14, ]))

# How close must a station be?
request <- list(x = znear(11.1, 0.2), y = 10)
zinspect(a, coords = xy, at = request)
nearby <- zplot(a, coords = xy, at = request, type = "line")
stopifnot(identical(nearby$y, q$y))
pair <- zfigure(map, nearby, ncol = 2) |>
  ztarget("2") |>
  zlabels(title = "Nearest station", xlab = "Day") |>
  ztarget(NULL)
zdescribe(pair)
zsave(pair, "lesson03-nearby.png", 154, 101, dpi = 215)

# Where was the patch on three different days?
signal_scale <- list(cmap = "tide", limits = c(0, 1))
maps <- zplot(
  a,
  at = list(time = list(3, 6, 9)), coords = xy, ncol = 3,
  titles = c("Day 3", "Day 6", "Day 9"),
  scales = signal_scale, aspect = "equal"
) |> zlabels(xlab = "East (km)", ylab = "North (km)", label = "Signal")
zsave(maps, "lesson03-days.png", 178, 70, dpi = 215)

# When does the patch pass the fixed station?
fig <- zfigure(maps, q, ncol = 2, font = 9)
zsave(fig, "lesson03-grid.png", 176, 148, dpi = 215)

# Follow the patch along a transect
sections <- zplot(
  a,
  index = list(y = c(11, 15)), coords = xy, ncol = 2,
  titles = c("10 km north", "14 km north"),
  scales = signal_scale
) |> zlabels(xlab = "Day", ylab = "East (km)", label = "Signal")
zsave(sections, "lesson03-sections.png", 155, 98, dpi = 215)

# When does the patch reach each station?
row_series <- zplot(
  a,
  coords = xy, at = list(y = 10, x = list(8, 11, 14)),
  titles = c("8 km east", "11 km east", "14 km east"),
  ncol = 1, share = "both", reference = 0.5
) |> zlabels(xlab = "Day", ylab = "Signal")
zsave(row_series, "lesson03-row.png", 135, 140, dpi = 215)
peaks <- vapply(row_series$panels, function(p) p$x[which.max(p$y)], numeric(1))
stopifnot(all(peaks == c(3, 6, 9)))

# Compare three tracks at two northings
tracks <- zplot(
  a,
  coords = xy, at = list(x = c(10, 12), y = list(8, 10)), group = "x", nrow = 2,
  titles = c("8 km north", "10 km north")
) |>
  zlabels(xlab = "Day", ylab = "Signal") |>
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
station_lines <- list(colour = colours)
paired <- zplot(
  a,
  coords = xy, locations = sites, titles = "station",
  at = list(time = c(2, 12)), appearance = station_lines,
  ncol = 1, reference = 0.5
) |> zlabels(xlab = "Day", ylab = "Signal")
zsave(paired, "lesson03-sites.png", 135, 140, dpi = 215)
stopifnot(all(paired$panels[[2]]$y == a[15, 12, 2:12]))

# Compare the three curves on one set of axes
together <- zplot(
  a,
  coords = xy, locations = sites, titles = "station",
  at = list(time = c(2, 12)), appearance = station_lines,
  layout = "overlay", reference = 0.5
) |> zlabels(xlab = "Day", ylab = "Signal")
zsave(together, "lesson03-overlay.png", 138, 82, dpi = 215)

# Does the choice of scale change the comparison?
by_station <- zplot(
  a,
  coords = xy, locations = sites, titles = "station",
  at = list(time = c(2, 12)), appearance = station_lines,
  type = "scatter", share = "x", inner = TRUE, ncol = 1
) |> zlabels(xlab = "Day", ylab = "Signal")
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
  ncol = 1
) |> zlabels(xlab = "Day", ylab = "Signal")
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
  at = list(station = list(1, 2)),
  coords = list(depth = zcoord(depth, units = "m"), station = 1:2),
  titles = c("Inshore", "Offshore"), share = "y",
  reference = 16
) |> zlabels(xlab = "Temperature (°C)")
zsave(profiles, "lesson03-profiles.png", 145, 105, dpi = 215)

# Try the same comparison at the Angola–Benguela front
if (requireNamespace("rzarr", quietly = TRUE)) {
  store <- rzarr::zarr_example(example = "ostia")
  sst <- rzarr::zarr_lazy(store, "sea_surface_temperature")
  november <- as.Date(c("2019-11-01", "2019-11-30"))
  latitudes <- c(-16.025, -17.025, -18.025)
  temperature <- list(reference = 20)
  rows <- list(ncol = 1, share = "both")
  meridian <- zplot(
    sst,
    at = list(lat = as.list(latitudes), lon = 11.025, time = november),
    layout = rows, annotations = temperature
  ) |> zlabels(ylab = "SST (°C)")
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
  ) |> zlabels(ylab = "SST (°C)")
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
    sampling = list(tolerance = 0.02),
    layout = list(mode = "overlay", locator = TRUE),
    annotations = temperature
  ) |> zlabels(ylab = "SST (°C)")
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
    reference = c(18, 20)
  ) |> zlabels(ylab = "SST (°C)")
  zsave(regional, "lesson03-region.png", 175, 134, dpi = 215)
  stopifnot(identical(
    regional$panels[[2]]$x,
    coast_series$panels[[2]]$x
  ))
} else {
  message("For lesson03-region.png install rzarr, sf, maps.")
}
