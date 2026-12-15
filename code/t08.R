# Crossing the date line
library(zplot)

# Keep the original positions
lon <- c(141, -125)
lat <- c(37, 45)
print(diff(lon))
print((diff(lon) + 180) %% 360 - 180)

# Change the central meridian
route <- function(mid, title) {
  zbasemap(central_longitude = mid, title = title) |>
    zroute(lon, lat, colour = "#C84927", width = .65)
}
fig <- zfigure(route(180, "Pacific centre"), route(0, "Greenwich centre"), ncol = 1, font = 8)

zsave(fig, "t08.png", 176, 115, dpi = 180)

# Use geosphere to calculate the distance in kilometres. Reverse the endpoints and check whether the distance changes.
a <- c(lon[1], lat[1])
b <- c(lon[2], lat[2])
km <- geosphere::distGeo(a, b) / 1000
print(km)
stopifnot(abs(km - geosphere::distGeo(b, a) / 1000) < 1e-6)
