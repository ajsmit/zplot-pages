# zplot version 2.1.0.9032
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
model <- function(ref) project(rast(input("bnds.tif"))[[c(3, 6, 7, 8, 9)]], ref, method = "near")
units <- c(
  "Sediments" = "#E7B658", "Upper crust" = "#D27047", "Middle crust" = "#9E415A",
  "Lower crust" = "#553459", "Mantle" = "#262945"
)
z <- crop(height, ext(1575000, 2850000, 1050000, 2115000))
r <- model(z)
p <- xy(c(34.8, 38, 39.8, 40.4, 42, 44.8), c(10.3, 11.7, 11.8, 12.8, 13.5, 15.4))
cut <- zslice(r, p,
  method = "contacts", levels = seq(-56000, 4500, 250),
  colours = units, scale = 1000, unit = "km", n = 960
)
view <- zlandscape(z,
  width = 4780, bearing = 8, altitude = 25, exaggeration = 5.6,
  shading = 17, opacity = .46, section = cut, lines = list(route(p, "#FFCA51", 7)),
  breaks = c(-2700, -10, 0, 500, 2000, 4000), rays = 24, ambient = .44,
  colours = c("#093650", "#69BDCF", "#E7C587", "#C87545", "#754758", "#4F405D")
)
sheet <- zplate(view, cut,
  layout = matrix(1:2, 2), heights = c(2.2, 1),
  title = "Through the Afar margin", subtitle = "01    /    ETHIOPIA AND THE RED SEA",
  tag = "VERTICAL SECTION     /     HEIGHT ×5.6", key = units,
  caption = c(
    "NOAA ETOPO 2022 relief   /   CRUST1.0 interfaces   /   Equal Earth centred on 17°E",
    "The gold line marks the route from the Ethiopian plateau towards the Red Sea. The section follows the model surface. Steps reflect the one-degree grid."
  )
)
zsave(sheet, "afar-fold.pdf", 420, 297, dpi = 320)
zsave(sheet, "afar-fold.png", 420, 297, dpi = 135)
