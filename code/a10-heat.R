# zplot version 2.1.0.9035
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
input <- archive("benguela.zip", "1ab8786a05180ea98fdf9651c3692a7704d9cf1db28b9de8b1dc3f4f1db262ae")
a <- readRDS(input("atlas.rds"))
h <- seq(0, -1200, -50)
# Reproject the annual fields to the same horizontal grid. Keep the
# nearest original wet mask and remove levels below the ETOPO seabed.
field <- function(v, bed) {
  r <- rast(
    nrows = length(a$y), ncols = length(a$x), nlyrs = length(h),
    xmin = 0, xmax = 21, ymin = -36, ymax = -10, crs = "EPSG:4326"
  )
  values(r) <- matrix(aperm(v[order(a$y, decreasing = TRUE), , match(h, a$h)], c(2, 1, 3)), ncol = length(h))
  dest <- aggregate(bed, 4, fun = "mean")
  f <- project(r, dest, method = "bilinear")
  b <- values(f)
  b[is.na(values(project(r, dest, method = "near"))) | outer(values(dest, mat = FALSE), h, ">=")] <- NA
  setValues(f, b)
}
sea <- c("#173054", "#245070", "#265678", "#428A96", "#96CFBC", "#E3D19D", "#E8945E", "#9A514B", "#FFEAC7")
lev <- c(-5400, -4200, -2500, -700, -1, 0, 750, 1600, 2600)
bed <- crop(height, ext(-1410000, 24000, -4008000, -3144000))
t <- field(a$t, bed)
b <- readRDS(input("casts.rds"))$ctd
st <- b[match(25:1, b$station), ]
p <- xy(st$lon, st$lat)
d <- c(0, cumsum(sqrt(rowSums(diff(p)^2))))
pal <- c("3" = "#1D2752", "6" = "#226A9A", "9" = "#3CA998", "12" = "#C7D893", "15" = "#FDA052", "18 °C" = "#B13946")
levels <- seq(-1200, 0, 5)
profile <- function(k) {
  s <- b[b$station == k, ]
  tapply(s$t, factor(round(s$z / 5) * 5, levels), mean, na.rm = TRUE)
}
casts <- vapply(25:1, profile, numeric(length(levels)))
marks <- data.frame(distance = d, height = -22, size = 1.65, colour = "#182846")
measured <- zslice(casts, p,
  z = levels, n = 1300, colours = pal, limits = c(3, 18),
  observations = marks, scale = c(1000, 1), unit = c("km", "m")
)
mean_field <- zslice(t, p,
  z = h, levels = levels, n = 1300, colours = pal, limits = c(3, 18),
  scale = c(1000, 1), unit = c("km", "m")
)
# Cut the temperature surfaces back to the northern side of the cruise.
# Keep the complete field above for panel B.
coords <- xyFromCell(t, seq_len(ncell(t)))
line <- approx(p[, 1], p[, 2], xout = coords[, 1], rule = 2)$y
t[which(coords[, 2] <= line + 6000)] <- NA
warm <- zmedium(t, z = h, level = 14, colour = "#FFC05E", opacity = .47)
cool <- zmedium(t, z = h, level = 7, colour = "#40BEB0", opacity = .68)
view <- zlandscape(bed,
  width = 4350, bearing = 14, altitude = 22, exaggeration = 65, shading = 22, ambient = .5,
  medium = list(warm, cool), section = measured, breaks = lev, colours = sea, lines = list(route(p, "#FFFDFB", 6)),
  sites = data.frame(x = p[c(1, 13, 25), 1], y = p[c(1, 13, 25), 2], z = 0, label = c("Station 25", "Station 13", "Station 1"))
)
plate <- zplate(view,
  "A    /    A10 ship profiles     +     28 September to 4 October 2011" = measured,
  "B    /    World Ocean Atlas     +     Annual mean for 1955–2022" = mean_field,
  layout = matrix(c(1, 1, 2, 3), 2, byrow = TRUE), heights = c(2.2, 1), key = c(pal, "7 °C surface" = "#40BEB0", "14 °C surface" = "#FFC05E"),
  title = "Temperature beneath the survey line", subtitle = "04     /     A10     +     CLIMATOLOGY", tag = "IN SITU TEMPERATURE     /     HEIGHT ×65",
  caption = c(
    "CCHDO 33RO20110926   /   World Ocean Atlas 2023   /   NOAA ETOPO 2022   /   Equal Earth centred on 17°E",
    "The upper view combines the 2011 section with two annual mean temperature surfaces. A and B share a route and colour scale. The dots show cast positions. Gaps indicate missing coverage."
  )
)
zsave(plate, "a10-heat.pdf", 420, 297, dpi = 320)
zsave(plate, "a10-heat.png", 420, 297, dpi = 135)
