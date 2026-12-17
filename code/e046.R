# zplot version 2.1.0.9017
# A changing seasonal range
# The mean of a seasonal cycle can stay the same while its range increases. We
# simulate two years of temperature and draw the mean as a line and the range as
# a ribbon. Follow the width of the ribbon from the beginning to the end.
library(zplot)
t <- 1:730
v <- 16 + 3 * sin(2 * pi * t / 365)
w <- .5 + t / 730
fig <- zribbon(t, v, v - w, v + w, xlab = "Day", ylab = "Simulated temperature (°C)")

zsave(fig, "e046.png", 124, 96, dpi = 225)
