# zplot version 2.1.0.9016
# Drawing a route across the date line
library(zplot)

# Keep the original positions
# Start and end positions
lon <- c(141, -125)
lat <- c(37, 45)
# The ordinary difference in longitude
print(diff(lon))
# The shorter way round
print((diff(lon) + 180) %% 360 - 180)

# Change the central meridian
# Draw the same route around any central meridian
route <- function(mid, title) {
  zbasemap(central_longitude = mid, title = title) |>
    zroute(lon, lat, colour = "#C84927", width = .65)
}
fig <- zfigure(route(180, "Pacific centre"), route(0, "Greenwich centre"), ncol = 1, font = 8)

zsave(fig, "t08.png", 176, 115, dpi = 180)

# Use the **geosphere** package to calculate the length of the route in
# kilometres. Does the distance change if you exchange the start and the end?
# distGeo() takes longitude first, then latitude
a <- c(lon[1], lat[1])
b <- c(lon[2], lat[2])
# Convert metres to kilometres
km <- geosphere::distGeo(a, b) / 1000
print(km)
# The reverse route has the same length
stopifnot(abs(km - geosphere::distGeo(b, a) / 1000) < 1e-6)
