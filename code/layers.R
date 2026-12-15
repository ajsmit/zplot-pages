dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the package root. Both maps use local Natural Earth polygons.
library(zplot)
library(sf)
library(rnaturalearth)

# A simulated field separates known zeroes, unavailable measurements and land.
lon <- seq(-114.45, -111.55, .1)
lat <- seq(28.05, 29.95, .1)
z <- outer(lat, lon, function(y, x) {
    .5 + .35 * sin(4 * (y - 28) - 2 * (x + 113)) + .15 * cos(6 * (x + 113))
})
z[4:7, 15:19] <- NA
z[13:16, 8:11] <- NA
z[18:20, 17:22] <- NA
z[9, 20] <- 0
land <- ne_countries(scale = 10, country = "Mexico", returnclass = "sf")
stations <- data.frame(lon = c(-113.95, -113.41, -113.03, -112.77, -112.14),
                       lat = c(29.80, 29.71, 29.40, 28.95, 28.43))
track <- st_as_sf(stations, coords = c("lon", "lat"), crs = 4326)
route <- st_sfc(st_linestring(as.matrix(stations)), crs = 4326)
stopifnot(!any(st_intersects(route, land, sparse = FALSE)))
track <- st_transform(track, 32612)
p <- zmap(z, coords = list(lat = lat, lon = lon), projection = "mercator",
          coast = FALSE, graticule = FALSE, limits = c(0, 1),
          label = "Simulated index", cmap = "Viridis")
p <- p |>
    zmissing(label = "Missing observation", spacing_mm = 1.65) |>
    zlayer(land, label = "Land", fill = "#D4D2D0", colour = "#53565A", width_mm = .14) |>
    zlayer(stations, type = "lines", source_crs = 4326, colour = "#182A36", width_mm = .36) |>
    zlayer(track, label = "Station", size_mm = 2.5, width_mm = .34) |>
    zframe(interval = .1, label_interval = .5)
stopifnot(identical(p$patterns[[1]]$mask, is.na(z)), !p$patterns[[1]]$mask[9, 20])
fig <- zfigure(p, title = "Survey coverage in the Gulf of California",
               subtitle = "Simulated stations and measurements on a 0.1\u00b0 grid",
               caption = "Land polygons from Natural Earth, 1:10 million     /     Cross-hatching marks missing measurements at sea")
dir.create("output", showWarnings = FALSE)
zsave(fig, "man/figures/layers.png", 177, 157, dpi = 180)
zsave(fig, "output/layers.pdf", 177, 157, dpi = 300)

# An optional file argument selects a local copy of the NOAA monthly climatology.
args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
    path <- args[1]
} else {
    path <- tempfile(fileext = ".nc")
    download.file(paste0("https://psl.noaa.gov/thredds/fileServer/Datasets/",
                         "noaa.ersst.v5/sst.mon.ltm.1991-2020.nc"), path, mode = "wb")
}
stopifnot(identical(rawToChar(readBin(path, "raw", 3L)), "CDF"))
aus <- ne_countries(scale = 10, country = c("Australia", "Papua New Guinea"), returnclass = "sf")
p <- zmap(path, variable = "sst", index = list(time = 1), projection = "mercator",
          extent = c(110, 160, -46, -10), coast = FALSE, graticule = FALSE,
          label = "Sea surface temperature (\u00b0C)", limits = c(12, 32), cmap = "thermal",
          interpolate = "bilinear", contours = c(16, 21, 26, 29), contour_labels = TRUE,
          contour_colour = c("white", "#102E3D", "#102E3D", "white")) |>
    zlayer(aus, fill = "#FFF3D3", colour = "#36352E", width_mm = .15) |>
    zframe(interval = 2, label_interval = 10, width_mm = 1.65)
fig <- zfigure(p, title = "January sea surface temperature around Australia",
               subtitle = "1991\u20132020 climatology    /    Mercator projection",
               caption = "NOAA ERSST v5, bilinear display     /     Grey marks missing values     /     Natural Earth, 1:10 million")
zsave(fig, "man/figures/frame.png", 179, 181, dpi = 180)
zsave(fig, "output/frame.pdf", 179, 181, dpi = 300)
