# A curved satellite swath
# Supply all four corner positions for each simulated grid cell. Curvature in the mesh reflects the sampling geometry.
library(zplot)
i <- 0:16
j <- 0:20
lon <- outer(i, j, function(i, j) 12 + .3 * j + .1 * i)
lat <- outer(i, j, function(i, j) -37 + .3 * i + .15 * sin(j / 4))
centre <- function(x) (x[-1, -1] + x[-1, -ncol(x)] + x[-nrow(x), -1] + x[-nrow(x), -ncol(x)]) / 4
fig <- zmesh(sin(centre(lon)) + cos(centre(lat)), lon, lat, projection = "mercator", coast = FALSE, label = "Simulated signal")

zsave(fig, "e090.png", 168, 121, dpi = 165)
