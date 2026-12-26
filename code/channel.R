# zplot version 2.1.0.9038
# The Mozambique Channel
# NOAA ETOPO 2022 with a Natural Earth shoreline and lakes
library(zplot)
library(zplot3d)
library(terra)
library(grid)
file <- file.path(Sys.getenv("ROOT", "."), "data", "channel.tif")
if (!file.exists(file)) {
  file <- tempfile(fileext = ".tif")
  download.file("https://ajsmit.github.io/zplot-pages/data/channel.tif", file, mode = "wb")
}
stopifnot(digest::digest(file = file, algo = "sha256") == "8cb99ac452a6a8f622272c6b739e1fc985a2b51ef2982f9b1c04833079778209")
z <- rast(file, guessCRS = FALSE)
if (!nzchar(crs(z))) crs(z) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
light <- data.frame(
  azimuth = c(298, 60, 178), elevation = c(24, 28, 45),
  colour = c("#FFBF74", "#51BAFF", "#F088BA"),
  weight = c(5, 3, 1), trace = c(TRUE, TRUE, FALSE), radius = c(5, 8, 0)
)
view <- zlandscape(z,
  shading = 11, altitude = 90, perspective = 0, ambient = .42,
  occlusion = .68, rays = 60, lights = light, width = 3700,
  gloss = .17, shininess = 56,
  breaks = c(-6000, -4500, -3500, -2200, -1100, -400, -50, 0, 250, 750, 1600, 3000),
  colours = c(
    "#161C38", "#123051", "#0D516C", "#168588", "#42AC97",
    "#89CBA5", "#F0EBB1", "#E4C890", "#B59167", "#7B5546", "#573746", "#F2B789"
  )
) |>
  zearth(
    scale = 50, download = TRUE, layers = c("lakes", "coast"),
    colours = c(lakes = "#3C9996", coast = "#142138CC"), width_mm = c(coast = .15)
  )
unit_mm <- function(x) unit(x, "mm")
paper <- "#F2EDDC"
ink <- "#172B36"
letters <- function(s, x, y, pt, face = 1, col = ink, just = "left", rot = 0, family = "sans") {
  grid.text(s, unit_mm(x), unit_mm(y),
    just = just, rot = rot,
    gp = gpar(col = col, fontfamily = family, fontface = face, fontsize = pt)
  )
}
plate <- zcompose(view, function(m, dpi) {
  grid.rect(gp = gpar(fill = paper, col = NA))
  letters("W E S T E R N    I N D I A N    O C E A N", 16, 407, 10, 2, "#8B4A32")
  letters("E Q U A L   E A R T H     /     1 7 ° E", 281, 407, 10, 2, "#8B4A32", "right")
  letters("The Mozambique Channel", 15, 391, 39, 1, ink, "left", 0, "serif")
  h <- 265 * ncol(m$data$image) / nrow(m$data$image)
  pushViewport(viewport(unit_mm(148.5), unit_mm(213), unit_mm(265), unit_mm(h)))
  zdraw(m, dpi)
  popViewport()
  xy <- function(lon, lat) {
    a <- project(cbind(lon, lat), "EPSG:4326", crs(z))
    cbind(16 + (a[, 1] - xmin(z) - 1000) * 265 / 1998000, 213 + (a[, 2] + 2260000) * 265 / 1998000)
  }
  name <- function(text, lon, lat, rotation, size = 14) {
    pos <- xy(lon, lat)
    for (t in seq(0, 2 * pi, length.out = 10)) {
      letters(text, pos[1] + cos(t) * .28, pos[2] + sin(t) * .28, size, 3, "#11243890", "centre", rotation, "serif")
    }
    letters(text, pos[1], pos[2], size, 3, "#FFF2CE", "centre", rotation, "serif")
  }
  name("M A D A G A S C A R", 46.9, -19.6, 68, 18)
  name("Lake Malawi  /  Nyasa", 34.48, -12, -82, 10)
  name("M O Z A M B I Q U E", 36.4, -15.6, 38, 14)
  name("C O M O R O S", 43.6, -12.7, -12, 10)
  name("M O Z A M B I Q U E     C H A N N E L", 41.2, -19.3, 70, 14)
  name("I N D I A N    O C E A N", 51.5, -24.3, 0, 12)
  for (lat in seq(-26, -10, 2)) {
    yp <- xy(40, lat)[2]
    letters(paste0(abs(lat), "°S"), 14.5, yp, 8, 1, ink, "right")
    grid.lines(unit_mm(c(16, 17.8)), unit_mm(rep(yp, 2)), gp = gpar(col = ink))
  }
  for (lon in seq(34, 52, 3)) {
    latitude <- project(matrix(c(2460000, ymax(z) - 1000), nrow = 1), crs(z), "EPSG:4326")[1, 2]
    xp <- xy(lon, latitude)[1]
    letters(paste0(lon, "°E"), xp, 382.4, 8, 1, ink, "centre")
    grid.lines(unit_mm(rep(xp, 2)), unit_mm(c(213 + h / 2, 211.2 + h / 2)), gp = gpar(col = ink))
  }
  letters("Height above EGM2008 (m)", 16, 36, 11, 2)
  lut <- colorRampPalette(m$data$colours)(550)
  grid.rect(unit_mm(83 + (seq_along(lut) - .5) * 198 / 550), unit_mm(36), unit_mm(198 / 550 + .04),
    unit_mm(3.3),
    gp = gpar(col = NA, fill = lut)
  )
  vals <- m$data$breaks
  letters(format(vals, big.mark = ",", trim = TRUE), seq(83, 281, length.out = length(vals)), 30, 8, 1, ink, "centre")
  letters("NOAA ETOPO 2022   /   2 km grid   /   Natural Earth lakes and coastline   /   Slope exaggeration 11×   /   Grid north upwards", 16, 17, 10)
})
zsave(plate, "channel.pdf", 297, 420, dpi = 345)
zsave(plate, "channel.png", 297, 420, dpi = 300)
