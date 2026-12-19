# zplot version 2.1.0.9033
# A geodesic over the Pacific
# The shortest route between these two ports crosses the Pacific. On a map
# centred on Greenwich the route is divided between the two edges. When we
# centre the map on 180°, it appears as one continuous line. Lesson 8 explains
# why.
library(zplot)
line <- function(k) zbasemap(central_longitude = k) |> zroute(c(140, -122), c(35, 38), colour = "#BD4325", width_mm = .65)
fig <- zfigure(line(0), line(180), ncol = 1, title = "Greenwich and Pacific centres", font = 8)

zsave(fig, "e095.png", 124, 96, dpi = 225)
