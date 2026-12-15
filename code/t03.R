# One array, two questions
library(zplot)

# Build a moving patch
y <- 0:20
x <- 0:30
day <- 1:15
a <- simplify2array(lapply(day, function(d) {
  outer(y, x, function(y, x) exp(-((x - d - 5)^2 + (y - 10)^2) / 18))
}))
print(dim(a))

# Take two slices
xy <- list(y = y, x = x, time = day)
p <- zplot(a,
  coords = xy, index = list(time = 6), title = "Day 6",
  label = "Signal", xlab = "East (km)", ylab = "North (km)"
)
q <- zplot(a,
  coords = xy, index = list(y = 11, x = 12), type = "line",
  xlab = "Day", ylab = "Signal", title = "Fixed station"
)
fig <- zfigure(p, q, ncol = 2, font = 9)

zsave(fig, "t03.png", 176, 115, dpi = 180)

# At what time should the maximum reach a station two kilometres farther east? Verify the original intersection and your prediction directly from the array.
stopifnot(p$z[11, 12] == q$y[6], q$y[6] == a[11, 12, 6])
print(which.max(a[11, 14, ]))
