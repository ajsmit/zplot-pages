# A harmonic signal with noise
# Recover the prominent periods in a simulated daily record. The spectrum uses equally spaced samples.
library(zplot)
set.seed(414)
t <- 0:364
v <- sin(2 * pi * t / 30) + .6 * cos(2 * pi * t / 7) + rnorm(365, sd = .35)
fig <- zspectrum(v, interval = 1, unit = "day")

zsave(fig, "e045.png", 168, 121, dpi = 165)
