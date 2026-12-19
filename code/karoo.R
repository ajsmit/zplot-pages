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
rocks <- read_grid("rock-units", "e6310a3d6aea675f796360bf251694e08432c2896e93bad967994d1a99893379")
rock_names <- c("Precambrian", "Cambrian to Carboniferous¹", "Carboniferous to Triassic¹", "Jurassic and Cretaceous¹", "Igneous rocks", "Cenozoic deposits", "Other units", "Inland water")
rock_col <- c("#C87057", "#DF9DA1", "#A1BA85", "#78ADAD", "#6D5678", "#F0D092", "#AD9476", "#386B88")
area <- ext(-720000, 2094000, -4614000, -2421000)
z <- crop(height, area)
g <- crop(rocks, area)
# Retain an explicit class where the elevation and geology coastlines differ.
classes <- ifel(z < 0, ifel(z < -3000, 1, ifel(z < -1000, 2, ifel(z < -200, 3, 4))), ifel(is.na(g), 5, 5 + g))
sea <- c("#254363", "#346080", "#50949F", "#95CED1", "#E4DBBF")
edges <- sf::st_boundary(sf::st_geometry(sf::st_as_sf(as.polygons(g))))
rivers <- zearth_data(scale = 50, layers = "rivers", download = TRUE)$geometry$rivers
rivers <- sf::st_set_crs(sf::st_crop(rivers, xmin = 7, xmax = 43, ymin = -39, ymax = -18), 4326)
lamps <- data.frame(azimuth = c(309, 70), elevation = c(24, 40), weight = c(4, 1), colour = "white")
plate <- zlandscape(z,
  values = classes, colours = c(sea, rock_col), breaks = .5 + 0:13,
  exaggeration = 42, shading = 14, altitude = 44, perspective = .32, lights = lamps,
  rays = 45, occlusion = .68, width = 4760, ambient = .48,
  lines = list(
    list(geometry = edges, colour = "#34233795", width = 1.35),
    list(levels = -200, colour = "#E8FFFF", width = 1.8),
    list(geometry = rivers, colour = "#063E69", width = 3.1)
  )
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
ink <- "#222B35"
accent <- "#90452E"
paper <- "#F8F4E9"
sheet <- zcompose(plate, function(p, dpi) {
  heading("01", "SOUTHERN AFRICA", "The Karoo and the continental shelf", "LOOKING NORTH     /     44° ABOVE THE HORIZON")
  paint(p, 177, 140, 326, 215, dpi)
  label("Geological units", 343, 234, 17, 2)
  for (i in 1:8) {
    y <- 221 - i * 9
    box(347, y, 8, 5, rock_col[i])
    label(rock_names[i], 354, y, 10)
  }
  label("Seabed depth  /  m", 343, 133, 15, 2)
  for (i in 1:5) {
    y <- 131 - i * 9
    box(347, y, 8, 5, sea[i])
    label(c("Over 3,000", "1,000 to 3,000", "200 to 1,000", "0 to 200", "Land without a unit")[i], 354, y, 10)
  }
  for (i in 1:3) {
    y <- 78 - i * 9
    box(347, y, 8, 2, c("#063E69", "#785950", "#87B2B8")[i])
    label(c("River", "Unit boundary", "200 m depth (white)")[i], 354, y, 10)
  }
  footer(
    "USGS 97-470-A   /   Natural Earth rivers   /   NOAA ETOPO 2022   /   3 km cells   /   Height ×42   /   Shading ×14",
    "¹ Groups include units spanning several periods. Boundaries follow the classified grid. River and terrain positions can differ at this scale."
  )
})
zsave(sheet, "karoo.pdf", 420, 297, dpi = 320)
zsave(sheet, "karoo.png", 420, 297, dpi = 135)
