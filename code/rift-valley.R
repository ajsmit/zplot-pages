# zplot version 2.1.0.9033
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
z <- crop(height, ext(840000, 2784000, -1992000, 2100000))
s <- places(
  c(40.666, 38.75, 36.82, 29.59, 34.55, 29.23, 37.35),
  c(13.601, 9.03, -1.29, -1.51, -12, -6.1, -3.07),
  c("Erta Ale", "Addis Ababa", "Nairobi", "Virunga", "Malawi", "Tanganyika", "Kilimanjaro")
)
pr <- sf::st_read(input("provinces.geojson"), quiet = TRUE)
edges <- sf::st_boundary(sf::st_geometry(pr))
physical <- zlandscape(z,
  sites = s, width = 1410, altitude = 90, perspective = 0,
  breaks = c(-4200, -100, 0, 200, 800, 1600, 2600, 5000),
  colours = c("#143054", "#6BACA7", "#97C6C8", "#D5B67B", "#C98755", "#844432", "#483147", "#FFF1CB"),
  shading = 17, rays = 22, ambient = .55, lines = list(list(levels = 0, width = 1.2, colour = "#FFFFFF"))
)
events <- zlandscape(z,
  sites = q, width = 1410, altitude = 90, perspective = 0,
  colours = c("#13223D", "#2B485D", "#284653", "#345C67", "#688E8D"),
  breaks = c(-3500, -1, 0, 1000, 4000), shading = 11, ambient = .65, rays = 0,
  lines = list(list(geometry = edges, width = 1.5, colour = "#A7E4EFC0"))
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
ink <- "#192F3D"
paper <- "#FAF7EE"
accent <- "#AB462C"
sheet <- zcompose(list(physical, events), function(p, dpi) {
  heading("01", "EAST AFRICAN RIFT", "From Afar to Lake Malawi", "2000 TO 2025     /     MAGNITUDE 4 AND ABOVE")
  for (i in 1:2) {
    x <- c(64, 170)[i]
    paint(p[[i]], x, 141, 98, 210, dpi)
    label(c("Relief    /    North at top", "Epicentres    /    Geological provinces")[i], x - 49, 247, 10, 2)
  }
  label("Reported depth  /  km", 235, 247, 10, 2)
  b <- ext(z)
  y <- function(n) 141 + (n - mean(c(b[3], b[4]))) * 98 / (b[2] - b[1])
  xx <- function(k) 235 + 4.1 * k
  for (k in seq(0, 40, 10)) {
    box(xx(k), 141, .16, 206, "#BBC5C6")
    label(k, xx(k), 33, 10, just = "centre")
  }
  for (l in seq(-12, 16, 4)) {
    h <- y(xy(36, l)[1, 2])
    box(317, h, 164, .14, "#B7C3BF")
    label(paste0(abs(l), "°", if (l == 0) "" else if (l < 0) "S" else "N"), 232, h, 9, just = "right")
  }
  grid.circle(u(xx(q$depth)), u(y(q$y)),
    r = u(q$size / 2),
    gp = gpar(fill = ifelse(q$depth == 10, "#B9944080", "#BF4522A0"), col = NA)
  )
  label("All longitudes combined", 397, 235, 12, 2, just = "right")
  label(sprintf("%s records at 10 km", format(sum(q$depth == 10), big.mark = ",")), 397, 226, 11, 2, "#88631D", "right")
  label(sprintf("%s at other depths", sum(q$depth != 10)), 397, 220, 11, 2, accent, "right")
  label("Magnitude", 397, 209, 10, 2, ink, "right")
  for (k in 4:6) {
    x <- 364 + (k - 4) * 13
    grid.circle(u(x), u(202), r = u((1.1 + 1.05 * (k - 4)) / 2), gp = gpar(fill = accent, col = NA))
    label(k, x + 3, 202, 10)
  }
  footer(
    "NOAA ETOPO 2022   /   USGS geological provinces and ComCat   /   27° to 45°E, 15°S to 16°N   /   Mixed magnitude scales",
    "Fine lines on the centre map show province boundaries. USGS may assign a depth of 10 km when observations poorly constrain depth. Symbols overlap."
  )
})
zsave(sheet, "rift-valley.pdf", 420, 297, dpi = 320)
zsave(sheet, "rift-valley.png", 420, 297, dpi = 135)
