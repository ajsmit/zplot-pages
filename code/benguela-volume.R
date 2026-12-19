# zplot version 2.1.0.9033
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
bed <- crop(height, ext(-1410000, 60000, -3972000, -2448000))
oxygen <- field(a$o, bed)
temperature <- field(a$t, bed)
low <- zmedium(oxygen, z = h, band = c(0, 100), colour = "#FF653D", opacity = .73, reference = 65000)
iso <- zmedium(temperature, z = h, level = 11, colour = "#52F0E6", opacity = .24)
survey <- readRDS(input("casts.rds"))
b <- survey$ctd
st <- b[match(25:1, b$station), ]
p <- xy(st$lon, st$lat)
d <- c(0, cumsum(sqrt(rowSums(diff(p)^2))))
pal <- c("100" = "#FC6047", "140" = "#F7A951", "180" = "#FAE0A0", "220" = "#3FC5BB", "260 µmol/kg" = "#22558C")
# Average samples into 5 m intervals. A missing interval leaves a gap.
levels <- seq(-1200, 0, 5)
profile <- function(k) {
  s <- b[b$station == k, ]
  tapply(s$o, factor(round(s$z / 5) * 5, levels), mean, na.rm = TRUE)
}
casts <- vapply(25:1, profile, numeric(length(levels)))
ink <- "#F9F7DF"
marks <- data.frame(distance = d, height = -22, colour = ink, size = 1.6)
section <- zslice(casts, p,
  z = levels, n = 1300, limits = c(100, 260), colours = pal, observations = marks,
  scale = c(1000, 1), unit = c("km", "m"), ink = ink
)
# Draw a vertical trace of each cast in the same oxygen scale.
profiles <- do.call(rbind, lapply(1:25, function(i) {
  j <- which(is.finite(casts[-length(levels), i]))
  data.frame(
    x = p[i, 1], y = p[i, 2], z = levels[j], xend = p[i, 1], yend = p[i, 2], zend = levels[j + 1],
    colour = colorRampPalette(pal)(161)[round(casts[j, i]) - 99], width = 10, arrow = FALSE
  )
}))
# Project short eastward and northward displacements at station latitude.
f <- survey$flow[match(st$station, survey$flow$station), ]
end <- xy(st$lon + f$u * 170000 / (111000 * cospi(st$lat / 180)), st$lat + f$v * 170000 / 111000)
arrows <- data.frame(
  x = p[, 1], y = p[, 2], z = f$z, xend = end[, 1], yend = end[, 2], zend = f$z,
  colour = "#FFFBE4", width = 7, arrow = TRUE
)
sites <- data.frame(x = p[c(1, 9, 17, 25), 1], y = p[c(1, 9, 17, 25), 2], z = 0, label = c("A10   /   25", "17", "09", "01"))
scene <- zlandscape(bed,
  width = 4500, exaggeration = 44, altitude = 14, bearing = -13, perspective = .12,
  shading = 24, ambient = .62, rays = 16, breaks = lev, colours = sea, medium = list(low, iso),
  traces = rbind(profiles, arrows), sites = sites, lines = list(route(p, "#FCDB93", 6))
)
plate <- zplate(scene,
  "Dissolved oxygen along A10   /   CTD profiles from station 25 to station 1" = section,
  title = "Oxygen across the Benguela margin", subtitle = "01     /     SOUTH-EAST ATLANTIC     +     A10",
  tag = "28 SEPTEMBER TO 4 OCTOBER 2011     /     HEIGHT ×44", layout = matrix(1:2, 2),
  heights = c(2.6, 1), background = "#0A1B2C", ink = ink, accent = "#56DAC7",
  key = c("O₂ ≤ 100 µmol/kg" = "#FF653D", "11 °C" = "#52F0E6", "Mean current" = "#FFFBE4", pal),
  caption = c(
    "World Ocean Atlas 2023 annual oxygen (1965–2022) and temperature (1955–2022)   /   ETOPO 2022   /   Equal Earth centred on 17°E",
    "The translucent fields show long-term means. Arrows show mean A10 currents at 35–85 m. White dots mark stations. Oxygen is interpolated between casts."
  )
)
zsave(plate, "benguela-volume.pdf", 420, 297, dpi = 320)
zsave(plate, "benguela-volume.png", 420, 297, dpi = 135)
