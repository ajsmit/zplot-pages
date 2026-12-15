# Which side of the hill?
library(zplot)

# Locate a known cell
h <- datasets::volcano
ij <- which(h == max(h), arr.ind = TRUE)[1, ]
print(ij)
print(h[ij[1], ij[2]])

# Give each cell a position
east <- 10 * (seq_len(ncol(h)) - 1)
north <- 10 * (seq_len(nrow(h)) - 1)
p <- zplot(h[nrow(h):1, ],
  coords = list(y = north, x = east),
  xlab = "Easting (m)", ylab = "Northing (m)", aspect = "equal",
  label = "Elevation (m)", cmap = "forest", contours = seq(100, 190, 10)
)
x <- east[ij[2]]
y <- 10 * (nrow(h) - ij[1])
fig <- zmark(p, x, y, "points", fill = "white", size = 3)

zsave(fig, "t01.png", 176, 115, dpi = 180)

# Find the elevation in the north-west corner of the plotted matrix. Which entry in the original matrix has the same value?
stopifnot(p$z[nrow(h), 1] == h[1, 1])
print(h[1, 1])
