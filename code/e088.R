# zplot version 2.1.0.9037
# Simulated temperature and salinity
# A temperature–salinity diagram helps oceanographers to recognise water masses.
# Each point in this simulated profile has a temperature, a salinity and a
# depth. Follow the points from the surface to 300 m and see how both properties
# change.
library(zplot)
depth <- seq(0, 300, 10)
temp <- 9 + 11 * exp(-depth / 80)
salt <- 34.5 + .4 * cos(depth / 95)
fig <- zts(temp, salt, depth)

zsave(fig, "e088.png", 124, 96, dpi = 225)
