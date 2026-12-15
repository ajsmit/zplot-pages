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
