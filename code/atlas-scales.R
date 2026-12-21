# zplot version 2.1.0.9034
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
z <- crop(height, ext(-2700000, -1590000, 3594000, 4032000))
lamps <- data.frame(
  azimuth = c(315, 65), elevation = c(29, 29),
  weight = c(4, 1.6), colour = c("#FFDBAA", "#97CBFF")
)
inks <- c("#294669", "#84BBBF", "#F8DFAD", "#E8AD69", "#C07249", "#7E4142", "#FAE2BC", "#FFFDF3")
m <- c(-3000, -1, 0, 650, 1250, 2000, 3000, 4100)
scales <- c(.65, 2.5, 8)
relief <- function(z, weights, width) {
  s <- weights > 0
  zlandscape(z,
    altitude = 90, perspective = 0, breaks = m, colours = inks, width = width,
    lines = if (width > 2000) list(list(levels = seq(0, 4000, 250), colour = "#42212670", width = 1.6)) else list(), lights = lamps, shading = 10, rays = 0, ambient = .36,
    relief = data.frame(sigma = scales[s], weight = weights[s])
  )
}
focus <- crop(z, ext(-2400000, -2052000, 3780000, 3936000))
views <- list(relief(z, c(.46, .32, .22), 4640))
for (i in 1:3) views[[1 + i]] <- relief(focus, diag(3)[i, ], 1550)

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
ink <- "#362836"
accent <- "#8A4125"
paper <- "#FAF3DF"
sheet <- zcompose(views, function(p, dpi) {
  heading("02", "MOROCCO", "Three scales of the High Atlas", "VERTICAL VIEW     /     GRID NORTH UP")
  paint(p[[1]], 210, 174, 390, 155, dpi)
  r <- 390 / (ncol(z) - 1)
  grid.rect(u(15 + r * ((xmin(focus) - xmin(z)) / 3000 + (ncol(focus) - 1) / 2)),
    u(174 + r * (mean(c(ymin(focus), ymax(focus))) - mean(c(ymin(z), ymax(z)))) / 3000),
    u(r * (ncol(focus) - 1)), u(r * (nrow(focus) - 1)),
    gp = gpar(col = paper, lwd = 1.2, fill = NA)
  )
  for (i in 1:3) {
    x <- 79 + 131 * (i - 1)
    paint(p[[1 + i]], x, 58, 128, 58, dpi)
    label(c("A     /     1.95 km", "B     /     7.5 km", "C     /     24 km")[i], x - 64, 92, 11, 2)
    label(c("46%", "32%", "22%")[i], x + 64, 92, 11, 2, accent, "right")
  }
  for (i in 3:8) {
    x <- 244 + 28 * (i - 3)
    box(x, 268, 7, 4, inks[i])
    label(format(m[i]), x + 5, 268, 10, 2)
  }
  label("m", 405, 268, 10, 2, ink, "right")
  footer(
    "NOAA ETOPO 2022    /    Height above EGM2008    /    3 km cells    /    Slope shading ×10    /    Contours every 250 m",
    "The upper view combines local slopes. The enlargements show each Gaussian scale separately, with the standard deviation and weight above each panel."
  )
})
zsave(sheet, "atlas-scales.pdf", 420, 297, dpi = 320)
zsave(sheet, "atlas-scales.png", 420, 297, dpi = 135)
