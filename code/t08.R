# zplot version 2.1.0.9033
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
# Choose the central meridian
pacific <- zbasemap(central_longitude = 180, title = "Pacific centre")
greenwich <- zbasemap(central_longitude = 0, title = "Greenwich centre")

# Trace the same route twice
trace_route <- function(view) {
  zroute(view, lon, lat, colour = "#C84927", width_mm = 0.65)
}
fig <- zfigure(trace_route(pacific), trace_route(greenwich), ncol = 1, font = 8)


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

# Which end of the route is which?
if (requireNamespace("sf", quietly = TRUE)) {
  ports <- data.frame(lon = lon, lat = lat)
  named <- trace_route(pacific) |>
    zcartography(labels = "degrees") |>
    zlayer(ports, source_crs = 4326) |>
    znames(lon, lat, c("Start", "End"), halo = "white")
  zsave(named, "lesson08-ports.png", 154, 101, dpi = 215)
} else {
  message("For lesson08-ports.png install sf.")
}
