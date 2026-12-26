# zplot version 2.1.0.9038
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
z <- crop(height, ext(-1440000, 3405000, -1500000, 1290000))
ref <- aggregate(z, 4)
r <- model(ref)
p <- xy(c(4, 10, 16, 23, 28, 30, 34, 37, 41, 47, 52), c(-2, 0, 1, 1.2, .2, -1, -2.5, -3, -4, -5, -4))
units[5] <- "#5C828B"
cut <- zslice(r, p,
  levels = seq(-60000, 6000, 250), method = "contacts", colours = units,
  dip = 68, scale = 1000, unit = "km", n = 1500, ink = "#FDF1D5"
)
lamps <- data.frame(
  azimuth = c(285, 67), elevation = c(24, 38), weight = c(6, 2),
  colour = c("#FFBD81", "#57BFE0"), trace = TRUE, radius = c(3, 4)
)
scene <- zlandscape(z,
  section = cut, width = 4930, alpha = .59, exaggeration = 21,
  altitude = 33, bearing = -8, perspective = .09, shading = 24, ambient = .43, lights = lamps,
  bounce = .45, bounces = 3, receiver = "slope", rays = 12, occlusion = .6,
  breaks = c(-5200, -3000, -500, -1, 0, 400, 1100, 2300, 4800),
  colours = c("#193C64", "#306B99", "#4D99AA", "#8DDACC", "#C6BF72", "#638C78", "#DF8E53", "#E56246", "#F3DEBC"),
  sites = data.frame(
    x = p[c(1, 4, 6, 8, 11), 1], y = p[c(1, 4, 6, 8, 11), 2],
    label = c("Atlantic Ocean", "Congo Basin", "Western Rift", "Northern Tanzania", "Indian Ocean")
  ),
  lines = list(route(p, "#FFF7BB", 7))
)
sheet <- zplate(scene,
  "Inclined section from west to east   /   68° dip to the right" = cut,
  layout = matrix(1:2, 2), heights = c(2.5, 1), key = units,
  title = "A continent in section", subtitle = "10    /    EQUATORIAL AFRICA     +     TWO OCEANS",
  tag = "HEIGHT ×21     /     THREE REFLECTIONS", background = "#102333", ink = "#FDF1D5", accent = "#FDAD77",
  caption = c(
    "CRUST1.0 interfaces and NOAA ETOPO 2022   /   Equal Earth centred on 17°E   /   Projected distance along the route",
    "The pale line shows the route on the relief. The section intersects the route at sea level and dips towards the south. Earth curvature is omitted."
  )
)
zsave(sheet, "equator-cut.pdf", 420, 297, dpi = 320)
zsave(sheet, "equator-cut.png", 420, 297, dpi = 135)
