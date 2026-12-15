dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root with zplot installed.
library(zplot)
dir.create("output", showWarnings = FALSE)
export <- function(fig, name, width, height) {
    zsave(fig, file.path("man/figures", paste0(name, ".png")), width, height, dpi = 180)
    zsave(fig, file.path("output", paste0(name, ".pdf")), width, height, dpi = 300)
}

panel <- function(latitude, title) {
    offset <- seq(-1.99, 1.99, length.out = 200)
    lat <- latitude + offset
    lon <- 12 + offset
    rad <- pi / 180
    a <- outer(lat, lon, function(phi, lambda)
        sin((phi - latitude) * rad / 2)^2 +
        cos(phi * rad) * cos(latitude * rad) * sin((lambda - 12) * rad / 2)^2)
    distance <- 2 * 6371 * asin(sqrt(a))
    zplot(distance, coords = list(lat = lat, lon = lon), title = title, units = "km",
          label = "Distance from the centre (km)", limits = c(0, 320), cmap = "tide",
          contours = 100, contour_labels = TRUE)
}
fig <- zfigure(panel(0, "a    Equator"), panel(-17, "b    17\u00b0S"), panel(60, "c    60\u00b0N"),
               ncol = 3, share = TRUE, title = "Map proportions at three latitudes",
               subtitle = "Each map spans 4\u00b0 of longitude and 4\u00b0 of latitude.",
               caption = "White contours mark 100 km from each centre on a sphere of radius 6,371 km.")
export(fig, "aspect", 210, 118)

relief <- zplot(volcano, contours = seq(100, 190, 5), index_contours = seq(100, 180, 20),
                contour_colour = "#60361D", cmap = c("#D2E3CF", "#FFF8DC", "#F6C78B"),
                label = "Elevation (m)", xlab = "Grid column", ylab = "Grid row")
export(zfigure(relief, title = "Maungawhau / Mount Eden",
               subtitle = "Contours at 5 m intervals with index contours every 20 m",
               caption = "R datasets, volcano    /    Digitised by Ross Ihaka    /    Approximate elevations"), "contours", 145, 205)
