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
b <- read.csv(input("stations.csv"))
st <- b[!duplicated(b$STNNBR), ]
st <- st[order(st$STNNBR, decreasing = TRUE), ]
p <- xy(st$LONGITUDE, st$LATITUDE)
d <- c(0, cumsum(sqrt(rowSums(diff(p)^2))))
b$distance <- d[match(b$STNNBR, st$STNNBR)]
z <- crop(height, ext(-1464000, 228000, -4101000, -3237000))
# The ETOPO surface and the model Moho share a horizontal grid.
moho <- project(rast(input("bnds.tif"))[[9]], z, method = "near")
contacts <- c(z, moho)
bed <- c("Crust" = "#B1684C", "Mantle" = "#523651")
crossing <- function(top, bottom, obs = NULL, col = bed, ink = "#213342") {
  zslice(contacts, p,
    levels = seq(bottom, top, length.out = 421), n = 1200,
    scale = 1000, unit = "km", method = "contacts", colours = col, observations = obs, ink = ink
  )
}
oxygen <- c("100" = "#A92342", "140" = "#D86E3B", "180" = "#CE9C45", "220" = "#138D99", "260 µmol/kg" = "#1E4279")
o <- subset(b, OXYGEN_FLAG_W == 2)
o$colour <- colorRampPalette(oxygen)(161)[pmax(1, pmin(161, round(o$OXYGEN) - 99))]
o$size <- 1.6
full <- crossing(2400, -42000)
water <- crossing(200, -5800, o)
# Show the terrain inland of the last station.
scene <- zlandscape(z,
  width = 4760, bearing = 0, altitude = 26, perspective = 0, opacity = .6,
  section = full, shading = 13, exaggeration = 6, rays = 20, lines = list(route(p, "#FFDC7C", 6)),
  sites = data.frame(
    x = p[, 1], y = p[, 2], size = 1.8, colour = "#FFFBDB",
    label = ifelse(st$STNNBR %% 6 == 1, paste("Station", st$STNNBR), "")
  )
)
sheet <- zplate(scene,
  "Dissolved oxygen   /   Bottles with quality flag 2" = water,
  "Crust and upper mantle   /   The same route at a different vertical scale" = full,
  layout = matrix(1:3, 3), heights = c(1.65, 1, 1), key = c(oxygen, bed),
  title = "From the abyss to the Benguela shelf", subtitle = "04    /    SOUTH ATLANTIC     +     A10",
  tag = "28 SEPTEMBER TO 4 OCTOBER 2011",
  caption = c(
    "CCHDO 33RO20110926   /   Stations 25 to 1   /   NOAA ETOPO 2022 and CRUST1.0   /   Height ×6 in the upper view",
    "The profile follows successive stations towards the African shelf. TEOS-10 converts pressure to height. Grid distances use Equal Earth centred on 17°E."
  )
)
zsave(sheet, "a10-section.pdf", 420, 297, dpi = 320)
zsave(sheet, "a10-section.png", 420, 297, dpi = 135)
