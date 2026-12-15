# A geodesic over the Pacific
# Connect two port coordinates by a geodesic. Change the map centre to place the Pacific crossing within one panel.
library(zplot)
line <- function(k) zbasemap(central_longitude = k) |> zroute(c(140, -122), c(35, 38), colour = "#BD4325", width = .65)
fig <- zfigure(line(0), line(180), ncol = 1, title = "Greenwich and Pacific centres", font = 8)

zsave(fig, "e095.png", 168, 121, dpi = 165)
