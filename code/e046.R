# A changing seasonal range
# Generate a deterministic cycle with a widening range. Draw the bounds separately from the seasonal mean.
library(zplot)
t <- 1:730
v <- 16 + 3 * sin(2 * pi * t / 365)
w <- .5 + t / 730
fig <- zribbon(t, v, v - w, v + w, xlab = "Day", ylab = "Simulated temperature (°C)")

zsave(fig, "e046.png", 168, 121, dpi = 165)
