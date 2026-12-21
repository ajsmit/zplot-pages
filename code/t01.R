# zplot version 2.1.0.9034
# Which way is north in a matrix?
library(zplot)

# Find the highest point
h <- datasets::volcano
class(h) # a matrix, which is an array with two dimensions

# Position of each cell centre, 10 m apart
east <- 10 * (seq_len(ncol(h)) - 1)
north <- 10 * (seq_len(nrow(h)) - 1)

# Establish the highest point in the volcano data and its coordinates
z <- h[, ncol(h):1] # western edge on the left, as plotted
ij <- arrayInd(which.max(z), dim(z)) # row and column of the maximum
x <- east[ij[2]]
y <- north[ij[1]]

# Plot the elevations and mark the highest point
# Draw the complete field
axes <- list(y = north, x = east)
hill <- zplot(z, coords = axes, aspect = "equal", cmap = "forest") |>
  zdeclare(units = "m")
print(hill)

# Name the quantities
p <- hill |> zlabels(
  xlab = "Easting (m)", ylab = "Northing (m)",
  label = "Elevation"
)
print(p)

# Locate the summit
fig <- p |>
  zisolines(levels = seq(100, 190, 10), labels = TRUE, index_contours = 140) |>
  zmark(x, y, fill = "white", size_mm = 3)


zsave(fig, "t01.png", 176, 115, dpi = 180)

# Find the elevation in the north-west corner of the plotted matrix. Which entry
# in the original matrix has the same value?
# North is the last row and west is the last column of the original
stopifnot(p$z[nrow(h), 1] == h[nrow(h), ncol(h)])
print(h[nrow(h), ncol(h)])

# Which ticks bracket the summit?
close <- p |>
  zmark(x, y, fill = "white", size_mm = 3) |>
  zaxes(
    x = x + c(-100, 100), y = y + c(-100, 100),
    xticks = x + c(-100, 0, 100), yticks = y + c(-100, 0, 100)
  )
zsave(close, "lesson01-summit.png", 154, 101, dpi = 215)
