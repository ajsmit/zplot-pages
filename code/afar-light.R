# zplot version 2.1.0.9038
library(zplot)
library(zplot3d)
library(terra)
library(grid)
read_grid <- function(name, sha) {
  f <- file.path(Sys.getenv("ROOT", "."), "data", paste0(name, ".tif"))
  if (!file.exists(f)) {
    f <- tempfile(fileext = ".tif")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/", name, ".tif"), f, mode = "wb")
  }
  stopifnot(digest::digest(file = f, algo = "sha256") == sha)
  r <- rast(f, guessCRS = FALSE)
  if (!nzchar(crs(r))) crs(r) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
  r
}
height <- read_grid("africa-relief", "77c95262bb6a7e7ecb6dd75327a4179fa1dcf0a941563885e4c7259b8beb8db0")
xy <- function(lon, lat) project(cbind(lon, lat), "EPSG:4326", crs(height))
places <- function(lon, lat, label) {
  a <- xy(lon, lat)
  data.frame(x = a[, 1], y = a[, 2], label = label)
}
z <- crop(height, ext(1530000, 2874000, 948000, 2022000))
s <- places(
  c(40.666, 40.48, 43.15, 39.47, 38.75, 37.31, 43.03), c(13.601, 12.595, 11.59, 13.5, 9.03, 12.04, 11.74),
  c("Erta Ale", "Dabbahu", "Djibouti", "Mekelle", "Addis Ababa", "Lake Tana", "Gulf of Tadjoura")
)
s$colour <- c(rep("#FF713B", 2), rep("#FFECB3", 5))
border <- sf::st_as_sfc(sf::st_bbox(sf::st_as_sf(as.polygons(ext(z), crs = crs(z)))))
loc <- zlandscape(aggregate(height, 5),
  altitude = 90, perspective = 0, shading = 11, rays = 0, width = 720,
  lines = list(list(geometry = sf::st_boundary(border), width = 6, colour = "#FF471F"))
)
lamps <- data.frame(
  azimuth = c(293, 75), elevation = c(24, 28), weight = c(5, 2), trace = TRUE,
  radius = c(2, 3), colour = c("#FFDDAB", "#A6BFFF")
)
view <- zlandscape(z,
  width = 4750, altitude = 43, perspective = .38, bearing = 348, exaggeration = 23,
  shading = 16, lights = lamps, bounce = .68, receiver = "slope", rays = 32, occlusion = .74, ambient = .34,
  breaks = c(-2400, -10, 0, 160, 700, 1800, 2900, 4400),
  colours = c("#183965", "#269EB4", "#D6CD9B", "#F8C388", "#C55D3A", "#834163", "#655280", "#FFE3BD"),
  transmission = .81, haze = "#9AA3CF", sites = s, inset = list(plot = loc, size = c(.133, .25))
)

# Specify the page in millimetres. The map keeps the camera aspect ratio.
u <- function(x) unit(x, "mm")
label <- function(s, x, y, size = 11, face = 1, col = ink, just = "left", family = "sans") {
  grid.text(s, u(x), u(y), just = just, gp = gpar(fontsize = size, fontface = face, col = col, fontfamily = family))
}
box <- function(x, y, w, h, col) grid.rect(u(x), u(y), u(w), u(h), gp = gpar(fill = col, col = NA))
paint <- function(p, x, y, w, h, dpi) {
  pushViewport(viewport(u(x), u(y), u(w), u(h)))
  zdraw(p, dpi)
  popViewport()
}
heading <- function(n, region, title, info) {
  grid.rect(gp = gpar(fill = paper, col = NA))
  label(paste("A F R I C A      /     ", n, "      +      ", region), 15, 284, 11, 2, accent)
  label(title, 14, 267, 42, 1, ink, "left", "serif")
  label(info, 405, 282, 11, 2, ink, "right")
  box(210, 254, 390, .22, accent)
}
footer <- function(a, b) {
  box(210, 26, 390, .22, accent)
  label(a, 15, 19, 11, 2)
  label(b, 15, 11, 10.5)
  label("EQUAL EARTH     /     17°E", 405, 15, 10, 2, accent, "right")
}
ink <- "#F5E7DA"
paper <- "#171A30"
accent <- "#F6A56E"
sheet <- zcompose(view, function(p, dpi) {
  heading("02", "AFAR", "Light on the volcanic margin", "HEIGHT ×23     /     CAMERA 43° ABOVE THE HORIZON")
  paint(p, 210, 140, 389, 219, dpi)
  footer(
    "NOAA ETOPO 2022   /   3 km cells   /   Red points mark Erta Ale and Dabbahu   /   Smithsonian Global Volcanism Program",
    "Warm light from 293° and cool light from 75°. Shading uses 16 times the relief and one diffuse reflection. The rectangle marks the extent before rotation."
  )
})
zsave(sheet, "afar-light.pdf", 420, 297, dpi = 320)
zsave(sheet, "afar-light.png", 420, 297, dpi = 135)
