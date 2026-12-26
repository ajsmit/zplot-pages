# zplot version 2.1.0.9037
library(zplot)
library(zplot3d)
library(terra)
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
eq <- crs(height)
xy <- function(lon, lat) project(cbind(lon, lat), "EPSG:4326", eq)
route <- function(p, colour = "#FFDB73", width = 5) {
  geom <- sf::st_sfc(sf::st_linestring(p), crs = eq)
  list(geometry = geom, width = width, colour = colour)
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
input <- archive("sections.zip", "ecb8650199f586748814b6829708f96f36c414fefe4e9bf5a26b8c9da6926bbe")
z <- crop(height, ext(-1050000, 1410000, -4545000, -2730000))
ref <- aggregate(z, 3)
bounds <- project(rast(input("bnds.tif")), ref, method = "near")
vp <- project(rast(input("vp.tif")), ref, method = "near")
# Each band begins at its upper contact. Keep speed constant within that layer.
vertical <- seq(-56000, 4000, 1000)
b <- values(bounds)
speed <- values(vp)
cube <- vapply(vertical, function(h) {
  j <- rowSums(b >= h)
  value <- speed[cbind(seq_len(nrow(b)), pmax(j, 1))]
  value[j < 3] <- NA_real_
  value
}, numeric(ncell(ref)))
v <- setValues(rast(ref, nlyrs = length(vertical)), cube)
p <- xy(c(6.7, 14, 18, 21, 24, 28, 31), c(-31, -32, -33, -32, -31, -30, -28))
pal <- c(
  "2" = "#F5DE94", "3" = "#FFB866", "4" = "#DD615D", "5" = "#AA355A", "6" = "#71385F",
  "7" = "#3B658D", "8" = "#1EAFB4", "9 km/s" = "#CAF2CD"
)
section <- zslice(v, p,
  z = vertical, levels = seq(-55000, 4000, 250), method = "nearest",
  colours = pal, limits = c(2, 9), scale = 1000, unit = "km", ink = "#EFF9FE"
)
view <- zlandscape(z,
  width = 4900, section = section, alpha = .45, exaggeration = 9, shading = 19,
  bearing = 12, altitude = 25, lines = list(route(p)), rays = 25
)
sheet <- zplate(view, section,
  layout = matrix(1:2, 2), heights = c(2, 1), key = pal,
  title = "P waves across southern Africa", subtitle = "03    /    FROM THE ATLANTIC TO THE HIGHVELD",
  tag = "MODELLED SPEED     /     HEIGHT ×9", background = "#101E32", ink = "#EFF9FE", accent = "#8DDECA",
  caption = c(
    "CRUST1.0 compressional wave speed   /   NOAA ETOPO 2022 relief   /   Equal Earth centred on 17°E",
    "The section follows the line from west to east. The calculation samples the one-degree model at 1 km vertical intervals and omits the water and ice layers."
  )
)
zsave(sheet, "cape-speed.pdf", 420, 297, dpi = 320)
zsave(sheet, "cape-speed.png", 420, 297, dpi = 135)
