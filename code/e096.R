# Equal radii at different latitudes
# Compare the page shape of equal geodesic circles along a meridian. Projection distortion varies with latitude.
library(zplot)
fig <- zbasemap(projection = "robinson")
for (y in seq(-60, 60, 30)) fig <- zcircle(fig, -25, y, 1100, colour = "#BC3E24", width = .55)

zsave(fig, "e096.png", 168, 121, dpi = 165)
