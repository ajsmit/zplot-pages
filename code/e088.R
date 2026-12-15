# Simulated temperature and salinity
# Trace a depth sequence through temperature–salinity space. Use depth as a third variable in the display.
library(zplot)
depth <- seq(0, 300, 10)
temp <- 9 + 11 * exp(-depth / 80)
salt <- 34.5 + .4 * cos(depth / 95)
fig <- zts(temp, salt, depth)

zsave(fig, "e088.png", 168, 121, dpi = 165)
