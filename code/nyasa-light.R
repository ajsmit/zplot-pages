# zplot version 2.1.0.9036
library(zplot)
library(zplot3d)
library(terra)
eq <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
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
input <- archive("nyasa.zip", "2dbbe3ee600fb076dda8a0f9a05049724411ba9c6180388f535311685634cd88")
lake <- project(rast(input("lake.tif")), eq, res = 500)
lake_crop <- crop(lake, ext(1581000, 1750000, -1630000, -1200000))
lamps <- data.frame(
  azimuth = c(290, 85), elevation = c(29, 32), weight = c(4, 2),
  trace = TRUE, radius = c(2, 4), colour = c("#FFE3C1", "#86DCEA")
)
detail <- crop(lake, ext(1636000, 1644000, -1403000, -1397000))
view <- function(index, k, small = FALSE) {
  z <- if (small) detail else lake_crop
  zlandscape(z,
    values = 474 - z, breaks = c(0, 140, 300, 500, 750),
    colours = c("#FFF1C2", "#F3B07D", "#BD525B", "#614277", "#263052"),
    altitude = 38, bearing = if (small) 78 else 9, exaggeration = if (small) 1 else 36, shading = if (small) 3 else 20, width = 1750,
    lines = list(list(levels = 474 - (if (small) seq(300, 650, 50) else c(100, 300, 500)), width = if (small) 4 else 2, colour = "#FFF3BB")),
    lights = lamps, ambient = .54, rays = 25,
    water = list(level = 474, colour = "#075970", ior = index, absorption = k, sky = "#96C6E0")
  )
}
sheet <- zplate(
  "A    /    Straight rays" = view(1, 0),
  "B    /    Refraction and reflection" = view(1.333, 0),
  "C    /    Selective absorption" = view(1.333, c(.006, .002, .001)),
  "Detail   /   No bending" = view(1, 0, TRUE),
  "Detail   /   Refracted" = view(1.333, 0, TRUE),
  "Detail   /   Refracted and attenuated" = view(1.333, c(.006, .002, .001), TRUE),
  layout = matrix(1:6, 2, byrow = TRUE), heights = c(1.6, 1),
  title = "Light beneath Lake Malawi", subtitle = "07    /    LAKE NYASA     +     OPTICAL EXPERIMENT",
  tag = "HEIGHT ×36 ABOVE     /     HEIGHT ×1 BELOW", ink = "#F6F1DB", background = "#0E2334", accent = "#72D6CA",
  caption = c(
    "Scholz & Lyons (2022), MGDS 330928   /   Equal Earth centred on 17°E   /   CC BY-NC-SA 3.0 US",
    "Upper views show 100, 300 and 500 m depth contours. The enlarged views use 50 m intervals. B and C use an index ratio of 1.333. Absorption is illustrative."
  )
)
zsave(sheet, "nyasa-light.pdf", 420, 297, dpi = 320)
zsave(sheet, "nyasa-light.png", 420, 297, dpi = 135)
