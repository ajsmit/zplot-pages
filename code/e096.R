# zplot version 2.1.0.9038
# Equal radii at different latitudes
# Every circle on this map has a radius of 1,100 km on the ground. Do they look
# the same size? The Robinson projection changes shapes with latitude, so equal
# distances on the Earth do not have equal lengths on the page.
library(zplot)
fig <- zbasemap(projection = "robinson")
for (y in seq(-60, 60, 30)) fig <- zcircle(fig, -25, y, 1100, colour = "#BC3E24", width_mm = .55)

zsave(fig, "e096.png", 124, 96, dpi = 225)
