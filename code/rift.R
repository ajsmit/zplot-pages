# zplot version 2.1.0.9035
# Light over the Horn of Africa
# Annual or seasonal sunlight would require solar positions and true slopes.
library(zplot)
library(zplot3d)
library(grid)
library(terra)

file <- file.path(Sys.getenv("ROOT", "."), "data", "africa-relief.tif")
if (!file.exists(file)) {
  file <- tempfile(fileext = ".tif")
  download.file("https://ajsmit.github.io/zplot-pages/data/africa-relief.tif", file, mode = "wb")
}
stopifnot(digest::digest(file = file, algo = "sha256") ==
  "77c95262bb6a7e7ecb6dd75327a4179fa1dcf0a941563885e4c7259b8beb8db0")
height <- rast(file, guessCRS = FALSE)
if (!nzchar(crs(height))) crs(height) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"

# Leave a margin around the detail so that ridges outside can cast shadows.
horn <- crop(height, ext(1230000, 3570000, 30000, 2370000))
detail <- ext(1758000, 2208000, 1230000, 1500000)
margin <- 48 * res(horn)[1]
highlands <- crop(height, detail + margin)
lamps <- data.frame(
  azimuth = c(305, 74, 188), elevation = c(24, 18, 48),
  colour = c("#FFCC89", "#66BDFF", "#FF8B91"), weight = c(5, 2.7, .9),
  trace = c(TRUE, TRUE, FALSE), radius = c(3, 7, 0)
)
levels <- c(-5500, -3500, -1800, -600, -100, -1, 0, 300, 750, 1500, 2300, 3200, 4600)
inks <- c(
  "#0B1C32", "#163D58", "#23697C", "#58AAA7", "#9FCDC0", "#D2E4CC",
  "#E8D8A7", "#E4AE6C", "#BE6E49", "#874740", "#653A45", "#AE8480", "#FFE5BD"
)
relief <- function(x, rays, occlusion, width) {
  zlandscape(x,
    lights = lamps, ambient = .39, shading = 14,
    rays = rays, occlusion = occlusion, altitude = 90, perspective = 0,
    breaks = levels, colours = inks, width = width
  )
}
map <- relief(horn, 48, .82, 3700) |>
  zearth(
    scale = 50, layers = c("coast", "lakes"), download = TRUE,
    colours = c(coast = "#162F37CB", lakes = "#5899A8"), width_mm = c(coast = .14)
  )
panels <- list(
  relief(highlands, 0, 0, 1700), relief(highlands, 48, 0, 1700),
  relief(highlands, 48, .82, 1700)
)

# Use physical dimensions for the A3 page. In plan view the limits
# of the terrain mesh coincide with the outer cell centres.
u <- function(x) unit(x, "mm")
ink <- "#182F39"
accent <- "#953F27"
label <- function(s, x, y, size, face = 1, col = ink, align = "left", family = "sans", angle = 0) {
  grid.text(s, u(x), u(y),
    just = align, rot = angle,
    gp = gpar(fontsize = size, fontfamily = family, fontface = face, col = col)
  )
}
rule <- function(x, y, col = ink, lwd = .6) grid.lines(u(x), u(y), gp = gpar(col = col, lwd = lwd))
draw <- function(p, x, y, w, h, dpi) {
  pushViewport(viewport(u(x), u(y), u(w), u(h)))
  zdraw(p, dpi)
  popViewport()
}
sheet <- zcompose(list(map, panels), function(objects, dpi) {
  grid.rect(gp = gpar(fill = "#FAF6EB", col = NA))
  label("E A S T   A F R I C A      /      T E R R A I N   A N D   B A T H Y M E T R Y", 17, 407, 10, 2, accent)
  label("01     /     EQUAL EARTH", 280, 407, 10, 2, accent, "right")
  label("The Horn of Africa", 16, 391, 39, 1, ink, "left", "serif")
  label("Height above EGM2008  (m)", 280, 397, 10, 2, ink, "right")
  lut <- colorRampPalette(inks)(520)
  grid.rect(u(163 + (seq_along(lut) - .5) * 117 / 520), u(391), u(117 / 520 + .02), u(3.6),
    gp = gpar(col = NA, fill = lut)
  )
  ticks <- c(-5500, -1800, -100, 0, 750, 2300, 4600)
  at <- 163 + (match(ticks, levels) - 1) * 117 / 12
  grid.segments(u(at), u(389.2), u(at), u(388), gp = gpar(col = ink, lwd = .7))
  label(format(ticks, trim = TRUE, big.mark = ","), at, 385.5, 8, 1, ink, "centre")
  draw(objects[[1]], 148.5, 245.5, 263, 263, dpi)
  scale <- 263 / (xmax(horn) - xmin(horn) - 3000)
  xy <- function(lon, lat) {
    a <- project(cbind(lon, lat), "EPSG:4326", crs(horn))
    cbind(17 + (a[, 1] - xmin(horn) - 1500) * scale, 114 + (a[, 2] - ymin(horn) - 1500) * scale)
  }
  # The curved meridians meet the lower and upper frame at different positions.
  for (lat in seq(3, 18, 3)) {
    y <- xy(37, lat)[1, 2]
    if (y > 114 && y < 377) {
      rule(c(15.8, 17), rep(y, 2))
      label(paste0(lat, "°N"), 14.6, y, 8, 1, ink, "right")
      rule(c(280, 281.2), rep(y, 2))
    }
  }
  for (edge in c(114, 377)) {
    lat <- project(
      matrix(c(2000000, if (edge == 114) 31500 else 2368500), nrow = 1),
      crs(horn), "EPSG:4326"
    )[1, 2]
    for (lon in seq(30, 54, 3)) {
      x <- xy(lon, lat)[1, 1]
      if (x > 17 && x < 280) {
        rule(rep(x, 2), edge + c(0, if (edge == 114) -1.2 else 1.2))
        if (edge == 377) label(paste0(lon, "°E"), x, 380.2, 8, 1, ink, "centre")
      }
    }
  }
  geo <- function(name, lon, lat, rot, size = 12, col = "#FFF5DA") {
    a <- xy(lon, lat)
    for (t in seq(0, 2 * pi, length.out = 12)) {
      label(name, a[1] + cos(t) * .26, a[2] + sin(t) * .26, size, 3, "#16263585", "centre", "serif", rot)
    }
    label(name, a[1], a[2], size, 3, col, "centre", "serif", rot)
  }
  geo("R E D   S E A", 40.6, 16.4, -48)
  geo("G U L F   O F   A D E N", 47.8, 12.7, 9)
  geo("I N D I A N    O C E A N", 49.7, 3.4, 0, 14)
  geo("Ethiopian Highlands", 37.2, 12.7, 10, 13)
  geo("Afar", 41.2, 11.8, -15)
  geo("Somali Plateau", 45.3, 7.1, 9, 13)
  geo("Kenya", 37.3, 2.1, 0)
  geo("Lake Turkana", 36.1, 3.5, 85, 10)
  grid.rect(u(17 + (mean(c(xmin(detail), xmax(detail))) - xmin(horn) - 1500) * scale),
    u(114 + (mean(c(ymin(detail), ymax(detail))) - ymin(horn) - 1500) * scale),
    u(450000 * scale), u(270000 * scale),
    gp = gpar(fill = NA, col = "#FFF9DB", lwd = 1.1)
  )
  label("Ethiopian Highlands", 17, 104, 19, 1, ink, "left", "serif")
  label("Three views of the outlined area    /    450 × 270 km on the grid", 280, 104, 10, 1, ink, "right")
  for (i in 1:3) {
    cx <- 59.5 + (i - 1) * 89
    pushViewport(viewport(u(cx), u(72), u(85), u(51), clip = "on"))
    draw(objects[[2]][[i]], 42.5, 25.5, 85 * (ncol(highlands) - 1) / 150, 85 * (nrow(highlands) - 1) / 150, dpi)
    popViewport()
    label(
      c("A    Local hill-shading", "B    Two lights cast shadows", "C    Less skylight in valleys")[i],
      cx - 42.5, 41, 11, 2
    )
  }
  rule(c(17, 280), c(34, 34))
  label("NOAA ETOPO 2022    /    3 km cells    /    Natural Earth lakes and coastline    /    Equal Earth centred on 17°E    /    Grid north upwards", 17, 26, 10)
  label("The map and C use the same lighting. Slope exaggeration 14×. The colours include the effects of illumination.", 17, 18, 10)
})
zsave(sheet, "rift.pdf", 297, 420, dpi = 345)
zsave(sheet, "rift.png", 297, 420, dpi = 160)

# Export the same three enlargements for the gallery comparison.
detail_view <- function(p, dpi) {
  draw(p, 75, 45, ncol(highlands) - 1, nrow(highlands) - 1, dpi)
}
for (i in 1:3) {
  window <- zcompose(panels[[i]], detail_view)
  zsave(window, paste0("rift-", LETTERS[i], ".png"), 150, 90, dpi = 203)
}
