# Nearest station domains
# Assign the closest simulated observation to each location. Mark the stations to see which estimates represent large areas.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
fig <- zgrid(x, y, z, gx, gx, "nearest") |> zmark(x, y, "points", colour = "white")

zsave(fig, "e011.png", 168, 121, dpi = 165)
