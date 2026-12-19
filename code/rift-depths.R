# zplot version 2.1.0.9032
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
archive <- function(name, sha) {
  f <- file.path(Sys.getenv("ROOT", "."), "data", name)
  if (!file.exists(f)) {
    f <- tempfile(fileext = ".zip")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/", name), f, mode = "wb")
  }
  stopifnot(digest::digest(file = f, algo = "sha256") == sha)
  path <- tempfile()
  unzip(f, exdir = path)
  function(name) file.path(path, name)
}
input <- archive("rift-fields.zip", "f3c88f3f2c7c1bf8b35df45f0de81af76791dfb08bd6c895fef5a4936e4055cb")
q <- read.csv(input("events.csv"))
pos <- xy(q$longitude, q$latitude)
q$x <- pos[, 1]
q$y <- pos[, 2]
q <- q[order(q$depth != 10, q$mag), ]
q$colour <- ifelse(q$depth == 10, "#F4D286A0", "#FB5934EB")
q$size <- 1.1 + 1.05 * (q$mag - 4)
q <- subset(q, longitude >= 27 & longitude <= 32 & latitude >= -12 & latitude <= 2)
q$z <- -1000 * q$depth
q$colour <- ifelse(q$depth == 10, "#73DDFFBF", "#FF7039")
q$size <- 1.65 + 1.35 * (q$mag - 4)
z <- crop(height, ext(897000, 1512000, -1584000, 309000))
# The section uses projected northing, which remains horizontal at bearing 90.
v <- zlandscape(z,
  bearing = 90, altitude = 26, exaggeration = 9, perspective = 0, opacity = .53,
  width = 4780, shading = 19, sites = q, ambient = .64, rays = 21,
  colours = c("#475190", "#7368A9", "#BB99CB", "#F2CEAF", "#FFEAAB"),
  breaks = c(0, 750, 1350, 2100, 4400)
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
paper <- "#0A172C"
ink <- "#EDFBFB"
accent <- "#72D9F1"
sheet <- zcompose(v, function(p, dpi) {
  heading("04", "WESTERN BRANCH", "Earthquakes beneath the rift", "27° TO 32°E     /     12°S TO 2°N     /     2000 TO 2025")
  w <- min(382, 128 * nrow(p$data$image) / ncol(p$data$image))
  paint(p, 214, 181, w, 128, dpi)
  label("North", 23, 244, 13, 2)
  label("South", 405, 244, 13, 2, ink, "right")
  label("Lakes aligned by latitude   /   Terrain opacity 53%   /   Height ×9   /   Looking east", 214, 244, 11, 2, ink, "centre")
  for (i in 1:4) {
    lat <- c(-.35, -2.05, -6.2, -10.3)[i]
    t <- 214 - w * (xy(30, lat)[1, 2] - mean(yFromRow(z, c(1, nrow(z))))) / ((nrow(z) - 1) * res(z)[1])
    label(c("Lake Edward", "Lake Kivu", "Lake Tanganyika", "Lake Mweru")[i], t, 228, 13, 3, accent, "centre", "serif")
    box(t, 221, .26, 6, accent)
  }
  label("Reported depth  /  km", 23, 109, 12, 2)
  for (i in 1:2) {
    at <- c(166, 244)[i]
    grid.circle(u(at), u(109), r = u(1.5), gp = gpar(fill = c(accent, "#FF7039")[i], col = NA))
    label(c(sprintf("10 km (%d)", sum(q$depth == 10)), sprintf("Other depths (%d)", sum(q$depth != 10)))[i], at + 4, 109, 11)
  }
  label("Diameter increases with magnitude", 405, 109, 10, 1, ink, "right")
  y <- function(d) 98 - 1.4 * d
  x <- function(n) 214 - w * (n - mean(yFromRow(z, c(1, nrow(z))))) / ((nrow(z) - 1) * res(z)[1]) * (1 - 1 / 4780)
  for (k in seq(0, 40, 10)) {
    box(214, y(k), w, .15, "#506078")
    label(k, 211 - w / 2, y(k), 10, 1, ink, "right")
  }
  for (l in seq(2, -12, -2)) {
    xx <- x(xy(30, l)[1, 2])
    label(paste0(abs(l), "°", if (l == 0) "" else if (l < 0) "S" else "N"), xx, 35, 10, 2, accent, "centre")
    box(xx, 70, .16, 56, "#506078")
  }
  grid.circle(u(x(q$y)), u(y(q$depth)), r = u(q$size / 2), gp = gpar(fill = q$colour, col = paper, lwd = .4))
  footer(
    "USGS ComCat   /   Magnitude 4 and above   /   NOAA ETOPO 2022   /   3 km cells   /   Both views use the same northing",
    "The oblique view places reported depths below a nominal zero. Depth references vary. Blue symbols include possible default depths. Overlapping symbols obscure some events."
  )
})
zsave(sheet, "rift-depths.pdf", 420, 297, dpi = 320)
zsave(sheet, "rift-depths.png", 420, 297, dpi = 135)
