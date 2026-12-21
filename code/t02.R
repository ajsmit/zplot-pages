# Requires zplot 2.1.0.9033 or later
# The order of observations along a transect
library(zplot)

# Keep the return journey in the table
# Simulated observations in sampling order
d <- data.frame(
  km = c(0, 2, 4, 6, 8, 6, 4, 2, 0),
  signal = c(4, 6, 8, 5, 3, 4, 6, 5, 3)
)
# Show the two records at 4 km
d[d$km == 4, ]
# Keep the original table for the return journey.
d_sorted <- d[order(d$km), ]

# Compare the two orderings
# Follow the instrument
a <- zplot(d, x = "km", y = "signal", type = "line") |>
  zlabels(title = "Sampling order")
print(a)

# Change only the order
b <- zplot(d_sorted, x = "km", y = "signal", type = "line") |>
  zlabels(title = "Distance order")
print(b)

# Mark each observation
fig <- zfigure(a, b, ncol = 1) |>
  zlabels(xlab = "Distance (km)", ylab = "Fluorescence (relative units)") |>
  zmark(pattern = "hatch", size_mm = 5)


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
  north,
  x = "km", y = "signal", type = "line", colour = "blue"
) |>
  zlabels(
    title = "Northern transect",
    xlab = "Distance (km)",
    ylab = "Fluorescence (relative units)"
  )

b <- zplot(
  south,
  x = "distance_km", y = "fluorescence", type = "line", colour = "blue"
) |>
  zlabels(
    title = "Southern transect",
    xlab = "Distance (km)",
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
zsave(from_panels, "lesson02-panel-colours.png", 176, 135, dpi = 215)
