# zplot version 2.1.0.9032
library(zplot)
library(zplot3d)
library(terra)
library(grid)
eq <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
xy <- function(lon, lat) project(cbind(lon, lat), "EPSG:4326", eq)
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
model <- rast(input("crust.tif"))
# Reproject the nine surfaces together. The original cells are one degree wide.
r <- project(model, rast(ext(1755000, 2565000, 1350000, 1860000), res = 3000, crs = eq), method = "near")
s <- read.csv(input("stations.csv"))
s$observed <- s$H - s$elevation / 1000
s$model <- -terra::extract(model[[9]], as.matrix(s[c("lon", "lat")]))[, 1] / 1000
s$group <- ifelse(substr(s$station, 1, 1) == "N", 1, 2)
station <- places(s$lon, s$lat, NA_character_)
station$colour <- c("#66F5FF", "#FFE66E")[s$group]
pal <- c("#E8B86D", "#CB704D", "#914058", "#562F52", "#252641")
block <- zlandscape(r[[3]],
  width = 3880, altitude = 22, bearing = 25, perspective = .1,
  base = -55000, exaggeration = 6, shading = 2, rays = 0, sites = station,
  breaks = c(-3000, 0, 100, 1700, 3200), colours = c("#284875", "#5097AB", "#AB866B", "#BDB297", "#F0E1C2"),
  strata = list(contacts = r[[c(6, 7, 8, 9)]], colours = pal)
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
paper <- "#F9F2E4"
ink <- "#272539"
accent <- "#A3402B"
sheet <- zcompose(block, function(p, dpi) {
  heading("05", "WESTERN AFAR", "Where the crust thins", "CRUST1.0     /     RECEIVER FUNCTIONS AT 24 STATIONS")
  paint(p, 169, 178, 305, 139, dpi)
  label("Regional model", 324, 233, 17, 2)
  for (i in 1:5) {
    y <- 230 - 9 * i
    box(328, y, 8, 5, pal[i])
    label(c("Sediment", "Upper crust", "Middle crust", "Lower crust", "Mantle")[i], 335, y, 11)
  }
  label("1° cells   /   Height ×6", 324, 172, 11, 2)
  label("Base at 55 km below sea level", 324, 164, 10)
  label("View towards 025°", 324, 156, 10)
  for (i in 1:2) {
    grid.circle(u(326), u(145 - i * 9), r = u(1.5), gp = gpar(fill = c("#66F5FF", "#FFE66E")[i], col = ink))
    label(c("Northern stations", "Southern stations")[i], 331, 145 - i * 9, 11)
  }
  label("Depth to the crust–mantle boundary below sea level  /  km", 16, 105, 13, 2)
  label("Dots and bars   /   Receiver functions and reported errors       Squares   /   CRUST1.0", 404, 105, 10, 2, ink, "right")
  for (i in 1:2) {
    d <- s[s$group == i, ]
    a <- 24 + (i - 1) * 199
    span <- list(c(39.25, 40.05), c(38.9, 41))[[i]]
    x <- function(lon) a + 178 * (lon - span[1]) / diff(span)
    y <- function(km) 92 - 1.24 * (km - 10)
    # Interpolate only between adjacent station estimates along longitude.
    for (edge in c(10, 50)) {
      grid.polygon(u(c(x(d$lon), rev(x(d$lon)))),
        u(c(y(d$observed), rep(y(edge), nrow(d)))),
        gp = gpar(fill = if (edge == 10) "#F1D9C1" else "#D7D2D3", col = NA)
      )
    }
    for (k in seq(10, 50, 10)) {
      box(a + 89, y(k), 178, .18, "#C2B9AE")
      label(k, a - 2, y(k), 9, 1, ink, "right")
    }
    label(c("Northern profile", "Southern profile")[i], a, 97, 10, 2, accent)
    for (l in list(seq(39.3, 40, .1), seq(39, 41, .25))[[i]]) label(paste0(l, "°E"), x(l), 35, 9, 1, ink, "centre")
    xx <- u(x(d$lon))
    grid.rect(xx, u(y(d$model)), u(2.6), u(2.6), gp = gpar(fill = NA, col = "#237987", lwd = 1.5))
    grid.segments(xx, u(y(d$observed - d$error)), xx, u(y(d$observed + d$error)), gp = gpar(col = accent, lwd = 1.3))
    grid.circle(xx, u(y(d$observed)), r = u(1.5), gp = gpar(fill = accent, col = paper, lwd = .5))
  }
  footer(
    "Laske et al. (2013), CRUST1.0   /   Ahmed et al. (2022), Table 1   /   Station elevation subtracted from crustal thickness",
    "The block shows model interfaces. The shaded boundary joins station estimates linearly by longitude. The profiles differ in extent. Station symbols can overlap."
  )
})
zsave(sheet, "afar-crust.pdf", 420, 297, dpi = 320)
zsave(sheet, "afar-crust.png", 420, 297, dpi = 135)
