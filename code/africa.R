# zplot version 2.1.0.9038
# ETOPO 2022, NOAA National Centers for Environmental Information
# https://doi.org/10.25921/fd45-gt74
library(zplot)
library(zplot3d)
library(grid)

# Some GeoTIFF drivers store Equal Earth in a separate .aux.xml file.
# Restore the documented horizontal CRS only for the verified grids below.
equal_earth <- function(path) {
  r <- terra::rast(path, guessCRS = FALSE)
  if (!nzchar(terra::crs(r))) {
    terra::crs(r) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m +no_defs"
  }
  r
}

file <- file.path(Sys.getenv("ROOT", "."), "data", "africa-relief.tif")
if (!file.exists(file)) {
  file <- tempfile(fileext = ".tif")
  download.file("https://ajsmit.github.io/zplot-pages/data/africa-relief.tif", file, mode = "wb")
}
stopifnot(digest::digest(file = file, algo = "sha256") ==
  "77c95262bb6a7e7ecb6dd75327a4179fa1dcf0a941563885e4c7259b8beb8db0")
sun <- data.frame(
  azimuth = c(305, 65, 175), elevation = c(31, 38, 20),
  colour = c("#FFE3BE", "#98C7FF", "#D58C73"), weight = c(5, 1.4, .55)
)
view <- zlandscape(
  equal_earth(file), width = 4000,
  altitude = 64, perspective = .22, exaggeration = 49, shading = 19,
  ambient = .42, rays = 96, lights = sun,
  breaks = c(-8000, -5500, -3500, -1000, -200, -1, 0, 400, 900, 1500, 2500, 4000, 7000),
  colours = c("#091730", "#153450", "#296883", "#359798", "#79C8BA", "#D5E9CB",
              "#66865C", "#B4BF80", "#E8CE86", "#E7A969", "#AB573C", "#743739", "#FFF5DC")
)
bar <- zrelief_key(view, at = seq(-8000, 6000, 1000), width_mm = 9,
                   map_width_mm = 420 * .756, depth_mm = 8, font = 10, labels = function(x) x/1000)
plate <- zcompose(list(view, bar), function(objects, dpi) {
  ink <- "#173243"
  grid.rect(gp = gpar(fill = "#F9F6EC", col = NA))
  place <- function(item, x, y, w, h) {
    pushViewport(viewport(x, y, width = w, height = h))
    zdraw(item, dpi)
    popViewport()
  }
  label <- function(text, y, size, face = 1, family = "sans", col = ink)
    grid.text(text, .803, y, just = "left",
              gp = gpar(fontsize = size, fontfamily = family, fontface = face, col = col))
  place(objects[[1]], .397, .509, .756, .93)
  grid.segments(.785, .042, .785, .958, gp = gpar(col = "#8A9D92", lwd = .65))
  label("P H Y S I C A L    A T L A S      /      0 1", .943, 9, 2, col = "#9A5234")
  label("Africa", .877, 50, 1, "serif")
  label("From ridge to abyss", .816, 19, 3, "serif")
  label("Height relative to EGM2008 (km)", .755, 11, 2)
  place(objects[[2]], .849, .482, .112, .509)
  label("Shadow from the height ramp", .222, 9, 3, "serif")
  label("Perspective from the south", .201, 11, 2)
  label("Vertical scale exaggerated 49 times.\nShading uses 19 times the terrain slope.\nLight from the north-west casts shadows.", .153, 10)
  label("NOAA  /  ETOPO 2022   ·   1 arc minute\nEqual Earth projection\n3 km cells, central meridian 17° E", .068, 9.5)
})
zsave(plate, "africa.pdf", 420, 297, dpi = 320)
zsave(plate, "africa.png", 420, 297, dpi = 130)

# Remove the sea and project the mountain shadows onto a horizontal sheet.
land <- file.path(Sys.getenv("ROOT", "."), "data", "africa-land.tif")
if (!file.exists(land)) {
  land <- tempfile(fileext = ".tif")
  download.file("https://ajsmit.github.io/zplot-pages/data/africa-land.tif", land, mode = "wb")
}
stopifnot(digest::digest(file = land, algo = "sha256") ==
  "b2e184963e069f804f54b3cb5e381c1e0ab811065a962843fafbefab54a61da6")
sun$elevation[1] <- 24
sun$azimuth[1] <- 298
mountains <- zlandscape(
  equal_earth(land), width = 4000, lights = sun, exaggeration = 141, shading = 22,
  perspective = 0, altitude = 66, ambient = .38, shadow = .009,
  breaks = c(-500, 0, 350, 850, 1500, 2800, 4000, 5500),
  colours = c("#325654", "#628B70", "#B6BB72", "#F1CF86",
              "#DB8650", "#923C2D", "#693837", "#FFF3DE")
)
scale <- zrelief_key(mountains, map_width_mm = 231, at = seq(0, 5000, 500),
                     labels = function(x) format(x, big.mark = ","), width_mm = 8)
sheet <- zcompose(list(mountains, scale), function(objects, dpi) {
  grid.rect(gp = gpar(fill = "#F5EDDC", col = NA))
  pushViewport(viewport(.39, .51, width = unit(231, "mm"), height = unit(297, "mm")))
  zdraw(objects[[1]], dpi)
  popViewport()
  grid.text("Africa", .843, .88, gp = gpar(fontfamily = "serif", fontsize = 46))
  grid.text("Height above EGM2008 (m)", .843, .78, gp = gpar(fontsize = 12))
  pushViewport(viewport(.814, .505, width = .16, height = .45))
  zdraw(objects[[2]], dpi)
  popViewport()
  grid.text("The shadow of the escarpment", .843, .222,
            gp = gpar(fontfamily = "serif", fontface = 3, fontsize = 17))
  grid.text("Light from 298° at 24° elevation\nVertical exaggeration 141×   /   Shading 22×\nHeight ramp at the central vertical scale",
            .843, .147, gp = gpar(fontsize = 10.5))
  grid.text("NOAA ETOPO 2022   ·   Natural Earth mask\nEqual Earth projection at 3 km",
            .843, .064, gp = gpar(fontsize = 9.5))
})
zsave(sheet, "africa-land.pdf", 420, 297, dpi = 320)
