# zplot version 2.1.0.9035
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
input <- archive("agulhas.zip", "5327d4cf9c166d7249cd386077f17ee700231df52da14810e185552b0cbde5eb")
file <- input("ring.nc")
nc <- ncdf4::nc_open(file)
read <- function(k) ncdf4::ncvar_get(nc, k)
x <- nc$dim$x$vals
y <- nc$dim$y$vals
h <- nc$dim$z$vals
dates <- as.Date(nc$dim$time$vals, origin = "1950-01-01")
centre <- xy(read("longitude"), read("latitude"))
surface <- function(k, i) t(ncdf4::ncvar_get(nc, k, c(1, 1, i), c(-1, -1, 1)))
bed <- crop(height, ext(-744000, 456000, -5160000, -3960000))
sea <- c("#102442", "#235378", "#468A9E", "#96D6CA", "#D1E2B1", "#E9B469", "#B56649", "#FBD7A0")
lev <- c(-5400, -4000, -2400, -800, -1, 0, 900, 2300)
ink <- "#F1F3E7"
paper <- "#08192A"
gold <- "#FFE09A"
segment <- function(x, y, z, colour, width) {
  j <- seq_len(length(x) - 1)
  data.frame(x = x[j], y = y[j], z = z, xend = x[j + 1], yend = y[j + 1], zend = z, colour = colour, width = width, arrow = FALSE)
}
# Integrate in seconds using velocities in projected metres per second.
days <- 1:16
seconds <- as.numeric(dates[days] - dates[1]) * 86400
velocity <- function(k) aperm(ncdf4::ncvar_get(nc, k, c(1, 1, 1), c(-1, -1, 16)), c(2, 1, 3))
u <- velocity("u")
v <- velocity("v")
seeds <- as.matrix(expand.grid(x = seq(-702000, 402000, 60000), y = seq(-5100000, -4020000, 57000), z = 0))
stream <- zflow3d(u[, , 1], v[, , 1],
  x = x, y = y, z = 0, seeds = seeds, step = 5400, steps = 26,
  colour = "#FEF8E4", width = 4, arrows = 23
)
bearing <- 2 * pi * (0:5) / 6
start <- cbind(centre[1, 1] + 74000 * cos(bearing), centre[1, 2] + 74000 * sin(bearing), 0)
trails <- zflow3d(u, v, x = x, y = y, z = 0, time = seconds, seeds = start, step = 3600, steps = 1440, width = 4)
time_ink <- c("Day 0" = "#D5F8FF", "20" = "#37E7CE", "40" = "#FFE47A", "60" = "#FF7B45")
trails$colour <- colorRampPalette(time_ink)(1440)[trails$segment]
path <- segment(centre[days, 1], centre[days, 2], 0, "#FFFFFF", 8)
ramp <- c("−0.6 m" = "#11223E", "−0.3" = "#254D75", "0" = "#426387", "+0.3" = "#833959", "+0.6" = "#E2563F")
area <- function(i, strokes) {
  # Use the native terrain grid for the coast and align anomaly colours.
  r <- rast(surface("sla", i)[nrow(u):1, ], ext = ext(min(x) - 6000, max(x) + 6000, min(y) - 6000, max(y) + 6000), crs = eq)
  colour <- resample(r, bed, method = "bilinear")
  flat <- clamp(bed, lower = 0)
  colour <- ifel(flat > 0, 1, ifel(is.na(colour), -1, clamp(colour, -.6, .6)))
  zlandscape(flat,
    values = colour, breaks = c(-.9, seq(-.6, .6, .3), .9), colours = c("#66757A", ramp, "#D8CEAA"),
    bearing = 0, altitude = 90, exaggeration = 4, perspective = 0, width = 2800, rays = 0, ambient = .82,
    traces = strokes[, names(path)], sites = data.frame(
      x = c(centre[i, 1], xy(18.42, -33.95)[1]),
      y = c(centre[i, 2], xy(18.42, -33.95)[2]), z = c(0, 1000), label = c("Ring", "Cape Town")
    )
  )
}
plate <- zplate(
  "A    /    Streamlines on 6 June 1999" = area(1, stream),
  "B    /    Particle paths from 6 June over the field on 5 August" = area(16, rbind(trails[, names(path)], path)),
  title = "Currents around the ring", subtitle = "02     /     SURFACE GEOSTROPHY     +     PARTICLE ADVECTION",
  tag = "CAPE BASIN     /     JUNE TO AUGUST 1999",
  key = c(ramp, time_ink, "Ring track" = "#FFFFFF", "No data" = "#66757A"), background = paper, ink = ink, accent = "#F6BC78",
  caption = c(
    "Sea-level anomaly and geostrophic velocities from Copernicus Marine DUACS   /   SSALTO/DUACS META4.0 DT via AVISO+   /   ETOPO 2022   /   Equal Earth 17°E",
    "Six virtual particles start 74 km from the first centre. Paths use four-day velocity samples and hourly integration. The white line in B connects the satellite-derived centres."
  )
)
zsave(plate, "agulhas-paths.pdf", 420, 297, dpi = 320)
zsave(plate, "agulhas-paths.png", 420, 297, dpi = 135)
ncdf4::nc_close(nc)
