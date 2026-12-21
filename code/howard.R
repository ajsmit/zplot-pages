# Requires zplot 2.1.0.9033 or later
# USGS 3DEP, ME MidCoast 2021, and USGS SIR 2009-5120, Tables 1, 5F-1 and 5G-1.
library(zplot)
library(sf)
file <- file.path(Sys.getenv("ROOT", "."), "data", "howard.tif")
if (!file.exists(file)) {
  file <- tempfile(fileext = ".tif")
  download.file("https://ajsmit.github.io/zplot-pages/data/howard.tif", file, mode = "wb")
}
stopifnot(digest::digest(file = file, algo = "sha256") == "ec9e2d1d0eee57906dde61f93942c7e63122ec6d01aabd905e0e648dbe11d80a")
grid <- zmap_data(file, crs = 26919, units = "m", attribution = "USGS 3DEP, ME MidCoast 2021")
map <- zplot(grid,
  aspect = "equal", cmap = c("#4E877F", "#9BC7AC", "#D5DBAC", "#F0DFAC", "#BF875A", "#E7CBA6"),
  limits = c(10, 85), contours = seq(15, 80, 5), index_contours = seq(20, 80, 10),
  contour_colour = "#44372197", contour_width_mm = 0.05027, index_width_mm = 0.10319,
  contour_labels = TRUE, contour_size = 8
) |>
  zlabels(label = "Elevation above NAVD 88 (m)") |>
  zrelief(
    shade = "tint", strength = .75, curved = TRUE,
    halo = "#FFF5DB", repeat_mm = 100, label_colour = "#312F25"
  )

# Convert the published NAD83 positions and true bearings to the grid.
geo <- data.frame(
  lon = -67 - 23 / 60 - c(41.24, 42.42) / 3600,
  lat = 44 + 37 / 60 + c(43.38, 40.87) / 3600
)
project <- function(d) st_coordinates(st_transform(st_as_sf(d, coords = 1:2, crs = 4269), 26919))
xy <- project(geo)
north <- project(transform(geo, lat = lat + .001)) - xy
angle <- atan2(north[, 1], north[, 2]) * 180 / pi
axis <- xy[1, ] - xy[2, ]
axis <- axis / sqrt(sum(axis^2))
route <- rbind(xy[2, ] - 35 * axis, xy[1, ] + 42 * axis)
terrain <- zprofile(map, route, spacing = 1, datum = "NAVD 88")

# Acoustic logs. Retain rows classified as Fracture.
obs <- read.table(text = "hole depth below_ft direction dip
C-114 6.17 12.90 237 65
C-114 6.21 12.99 234 64
C-114 8.83 19.18 185 11
C-114 10.43 22.97 262 34
C-114 10.49 23.11 353 87
C-114 12.66 28.22 355 86
C-114 13.46 30.12 197 78
C-114 13.49 30.19 161 14
C-114 14.17 31.79 66 86
C-114 14.75 33.15 251 86
C-114 14.79 33.24 240 77
C-114 14.98 33.71 102 20
C-114 16.62 37.56 279 66
C-114 21.51 49.12 233 52
C-114 21.88 49.99 144 25
C-501 5.30 11.10 184 23
C-501 10.43 24.37 137 83
C-501 13.55 32.43 313 86
C-501 13.84 33.19 114 26", header = TRUE)
ids <- c("C-114", "C-501")
ground <- (c(237.30, 221.60) - c(2.30, 2.70)) * .3048
casing <- c(2.30, 3.30) * .3048
holes <- lapply(seq_along(ids), function(i) {
  a <- obs[obs$hole == ids[i], ]
  zborehole(c(xy[i, ], ground[i] + casing[i]),
    depth = c(0, a$depth),
    azimuth = c(25, 77)[i] + angle[i], section = terrain, corridor = 12,
    tvd = c(0, casing[i] + a$below_ft * .3048)
  )
})
names(holes) <- ids
obs$dip_direction <- (obs$direction + angle[match(obs$hole, ids)]) %% 360
section <- zsection(holes, structures = obs, surface = terrain, trace_m = 4)
stopifnot(
  all(section$structures$inside),
  max(abs(section$structures$elevation - (ground[match(obs$hole, ids)] - obs$below_ft * .3048))) < 1e-6
)
print(section$structures[, c("hole", "depth", "offset", "apparent_dip")])
sheet <- zsheet(map, "Fractures beneath Howard Mountain",
  subtitle = "03     /     MACHIASPORT, MAINE     •     5 m CONTOURS",
  profile = section, profile_mm = 116, key = "auto", ticks = 40, scale = 1000,
  caption = "USGS 3DEP   /   1 m terrain   •   USGS SIR 2009-5120   /   Acoustic logs, 2006   •   NAD83 / UTM 19N   •   Elevations relative to NAVD 88"
)
zsave(sheet, "howard.pdf", 297, 420)
zsave(sheet, "howard.png", 297, 420, dpi = 155)

# Enlarge the two logs. A shorter orientation mark separates nearby observations.
close <- zsection(holes, structures = obs, surface = terrain, trace_m = 1.6)
a <- zaxes(close, x = c(29, 51), y = c(53, 75))
b <- zaxes(close, x = c(111, 133), y = c(53, 75))
details <- zfigure(a, b, ncol = 2)
zsave(details, "howard-logs.pdf", 297, 161)
zsave(details, "howard-logs.png", 297, 161, dpi = 170)
write.csv(section$structures, "howard.csv", row.names = FALSE)
