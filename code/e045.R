# zplot version 2.1.0.9032
# A harmonic signal with noise
# Can we recover a hidden cycle from a noisy record? We simulate a year of daily
# data with cycles of 30 and 7 days and then calculate the spectrum. Look for
# peaks at 1/30 and 1/7 cycles per day. This method needs observations at
# regular intervals.
library(zplot)
set.seed(414)
t <- 0:364
v <- sin(2 * pi * t / 30) + .6 * cos(2 * pi * t / 7) + rnorm(365, sd = .35)
fig <- zspectrum(v, interval = 1, unit = "day")

zsave(fig, "e045.png", 124, 96, dpi = 225)
