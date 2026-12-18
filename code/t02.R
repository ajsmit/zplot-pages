# Requires zplot 2.1.0.9030 or later
# The order of observations along a transect
# Keep the return journey in the table
remotes::install_github("ajsmit/zplot", upgrade = "never", force = TRUE)

library(zplot)

# Prepare the data (base R)
# Simulated observations in sampling order
d <- data.frame(
  km = c(0, 2, 4, 6, 8, 6, 4, 2, 0),
  signal = c(4, 6, 8, 5, 3, 4, 6, 5, 3)
)
# Show the two records at 4 km
d[d$km == 4, ]

# Compare the two orderings
# Prepare the data (base R)
# A copy of the table sorted by distance
d_sorted <- d[order(d$km), ]

# Draw the figure (zplot)
# The table in sampling order
a <- zplot(
  d,
  x = "km",
  y = "signal",
  type = "line",
  colour = "blue",
  title = "Sampling order",
  xlab = "Distance (km)",
  ylab = "Fluorescence (relative units)"
)
# The copy sorted by distance
b <- zplot(
  d_sorted,
  x = "km",
  y = "signal",
  type = "line",
  colour = "blue",
  title = "Sequential order",
  xlab = "Distance (km)",
  ylab = "Fluorescence (relative units)"
)
# Place the panels one above the other and mark every observation
fig <- zfigure(a, b, ncol = 1) |>
  zmark(pattern = "hatch", size_mm = 6)

zsave(fig, "t02.png", 176, 115, dpi = 180)

# How far did the instrument travel along the transect? Compare the total
# distance travelled with the displacement between the first and last samples.
# Total distance travelled
sum(abs(diff(d$km)))
# Displacement between the first and last samples
d$km[nrow(d)] - d$km[1]

# Mark observations from two data frames
# Prepare the data (base R)
north <- data.frame(
  km = c(0, 2, 4, 6, 8),
  signal = c(3, 5, 8, 6, 4)
)
south <- data.frame(
  distance_km = c(0, 3, 5, 8),
  fluorescence = c(4, 8, 5, 3)
)

# Draw the figure (zplot)
a <- zplot(
  north, x = "km", y = "signal", type = "line", colour = "blue",
  title = "Northern transect", xlab = "Distance (km)",
  ylab = "Fluorescence (relative units)"
)

b <- zplot(
  south, x = "distance_km", y = "fluorescence", type = "line", colour = "blue",
  title = "Southern transect", xlab = "Distance (km)",
  ylab = "Fluorescence (relative units)"
)

# Mark the observations in each panel (zplot 2.1.0.9029 or later)
transects <- zfigure(a, b, ncol = 1) |>
  zmark(pattern = "hatch", size_mm = 6)
zsave(transects, "lesson02-panel-marks.png", 176, 135, dpi = 215)

# Choose a point colour for each transect
from_panels <- zfigure(
  a |> zmark(pattern = "hatch", size_mm = 6, colour = "navy"),
  b |> zmark(pattern = "hatch", size_mm = 6, colour = "darkorange3"),
  ncol = 1
)
# Or edit the marks already drawn in the preceding example
coloured_transects <- transects |>
  zedit(panel = 1, mark = 1, colour = "navy") |>
  zedit(panel = 2, mark = 1, colour = "darkorange3")
stopifnot(identical(from_panels, coloured_transects))
zsave(coloured_transects, "lesson02-panel-colours.png", 176, 135, dpi = 215)
