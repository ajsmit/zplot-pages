# zplot version 2.1.0.9035
library(zplot)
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
input <- archive("sections.zip", "ecb8650199f586748814b6829708f96f36c414fefe4e9bf5a26b8c9da6926bbe")
b <- read.csv(input("stations.csv"))
st <- b[!duplicated(b$STNNBR), ]
st <- st[order(st$STNNBR, decreasing = TRUE), ]
p <- xy(st$LONGITUDE, st$LATITUDE)
d <- c(0, cumsum(sqrt(rowSums(diff(p)^2))))
b$distance <- d[match(b$STNNBR, st$STNNBR)]
z <- crop(height, ext(-1464000, 228000, -4101000, -3237000))
# The ETOPO surface and the model Moho share a horizontal grid.
moho <- project(rast(input("bnds.tif"))[[9]], z, method = "near")
contacts <- c(z, moho)
bed <- c("Crust" = "#B1684C", "Mantle" = "#523651")
crossing <- function(top, bottom, obs = NULL, col = bed, ink = "#213342") {
  zslice(contacts, p,
    levels = seq(bottom, top, length.out = 421), n = 1200,
    scale = 1000, unit = "km", method = "contacts", colours = col, observations = obs, ink = ink
  )
}
ink <- "#F1F7EE"
pal <- c("Low" = "#FECD78", "Q1" = "#F58257", "Mid" = "#D55181", "Q3" = "#9A83CE", "High" = "#61E5DE")
# Include each observation according to the quality flag of its own variable.
marks <- function(name, low, high) {
  a <- b[b[[paste0(name, "_FLAG_W")]] == 2, ]
  k <- (a[[name]] - low) / (high - low)
  a$colour <- colorRampPalette(pal)(201)[1 + round(200 * pmin(1, pmax(0, k)))]
  a$size <- 2.5
  crossing(180, -5550, a, c("#304763", "#445265"), ink)
}
sheet <- zplate(
  "Dissolved oxygen   /   100 to 265 µmol/kg" = marks("OXYGEN", 100, 265),
  "Nitrate   /   0 to 35 µmol/kg" = marks("NITRAT", 0, 35), layout = matrix(1:2, 2),
  title = "Water samples along the eastern A10 section", subtitle = "05    /    SOUTH ATLANTIC     +     A10",
  tag = "R/V RONALD H. BROWN     /     2011", background = "#0A1B2D", ink = ink, accent = "#6BDED5",
  key = setNames(pal, c("Minimum", "Quarter", "Midpoint", "Three quarters", "Maximum")),
  caption = c(
    "CCHDO 33RO20110926   /   NOAA ETOPO 2022   /   Equal Earth centred on 17°E   /   28 September to 4 October",
    "Each point represents a bottle sample with quality flag 2. The two rows use separate concentration ranges. The seabed follows the same 3 km grid in both sections."
  )
)
zsave(sheet, "a10-nutrients.pdf", 420, 297, dpi = 320)
zsave(sheet, "a10-nutrients.png", 420, 297, dpi = 135)
