# zplot version 2.1.0.9037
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
sea <- read_grid("channel", "8cb99ac452a6a8f622272c6b739e1fc985a2b51ef2982f9b1c04833079778209")
z <- crop(sea, ext(1540000, 2440000, -2690000, -2090000))
lamps <- data.frame(
  azimuth = c(302, 61), elevation = c(32, 38), weight = c(4, 2),
  colour = c("#FFD7A6", "#97DEFD"), trace = TRUE, radius = c(3, 2)
)
shoals <- function(k, px) {
  zlandscape(z,
    width = px, altitude = 47, bearing = 8, exaggeration = 28, shading = 17,
    colours = c("#30406A", "#447F96", "#80C4B3", "#F1E7B3", "#F2C382", "#AA5141", "#653449"),
    breaks = c(-3500, -1200, -200, 0, 150, 650, 1500), rays = 18, occlusion = .48,
    lights = lamps, bounce = .38, bounces = 3, receiver = "slope",
    lines = list(list(levels = -200, colour = "#FDF4BD", width = px / 720)),
    water = list(level = 0, ior = 1.333, absorption = k, colour = "#063D56", sky = "#86BFC5")
  )
}
sheet <- zplate(
  "Shelf and slope   /   Selective absorption" = shoals(c(.005, .0011, .0006), 3310),
  "No absorption" = shoals(0, 1720),
  "Stronger absorption" = shoals(c(.05, .02, .009), 1720),
  layout = matrix(c(1, 1, 2, 1, 1, 3), 2, byrow = TRUE), widths = c(1, 1, 1.05),
  title = "The Sofala Bank", subtitle = "08    /    MOZAMBIQUE     +     INDIAN OCEAN", tag = "CAMERA 47°     /     HEIGHT ×28",
  caption = c(
    "NOAA ETOPO 2022   /   2 km grid   /   Equal Earth centred on 17°E   /   Three diffuse reflections",
    "The pale line follows the 200 m isobath. All views use identical topography. Optical coefficients vary between panels to illustrate light loss with path length."
  )
)
zsave(sheet, "sofala.pdf", 420, 297, dpi = 320)
zsave(sheet, "sofala.png", 420, 297, dpi = 135)
