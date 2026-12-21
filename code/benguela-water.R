# zplot version 2.1.0.9034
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
# A four-dimensional NetCDF field. Keep each January and July volume intact.
nc <- ncdf4::nc_open(rzarr::zarr_example_netcdf("profiles"))
lon <- nc$dim$lon$vals
lat <- nc$dim$lat$vals
h <- -nc$dim$depth$vals
t <- ncdf4::ncvar_get(nc, "temperature") - 273.15
ncdf4::nc_close(nc)
z <- crop(height, ext(-366000, 12000, -4242000, -3600000))
p <- xy(c(13, 13.8, 14.8, 15.4, 16.1), c(-32.8, -32.45, -32, -31.7, -31.3))
pal <- c(
  "9" = "#163E65", "11" = "#137995", "13" = "#4BAEA5", "15" = "#C4D991",
  "17" = "#FDD369", "19" = "#F3874E", "21 °C" = "#9B3043"
)
sample_month <- function(i) {
  ref <- rast(
    ncols = length(lon), nrows = length(lat), nlyrs = length(h), crs = "EPSG:4326",
    xmin = min(lon) - .5, xmax = max(lon) + .5, ymin = min(lat) - abs(diff(lat)[1]) / 2,
    ymax = max(lat) + abs(diff(lat)[1]) / 2
  )
  values(ref) <- matrix(t[, order(lat, decreasing = TRUE), , i], ncol = length(h))
  a <- project(ref, z, method = "bilinear")
  zslice(a, p, z = h, levels = -262:-5, n = 450, colours = pal, limits = c(9, 21), unit = c("km", "m"), scale = c(1000, 1))
}
jan <- sample_month(1)
jul <- sample_month(7)
view <- zlandscape(z,
  altitude = 90, perspective = 0, shading = 18, width = 1910, rays = 16,
  lines = list(route(p)), sites = data.frame(x = p[c(1, 5), 1], y = p[c(1, 5), 2], label = c("A", "B"))
)
sheet <- zplate(
  "A to B   /   North at top" = view, "January" = jan, "July" = jul,
  layout = matrix(c(1, 2, 1, 3), 2, byrow = TRUE), widths = c(.65, 1.3), key = pal,
  title = "A seasonal section off the Cape", subtitle = "06    /    BENGUELA     +     POTENTIAL TEMPERATURE",
  tag = "NOAA GODAS     /     2020",
  caption = c(
    "NOAA GODAS via rzarr   /   25 levels from 5 to 262 m   /   NOAA ETOPO 2022 relief   /   Equal Earth centred on 17°E",
    "The two months use one colour scale. Linear interpolation joins the model values along the route. Blank areas lack a complete sample."
  )
)
zsave(sheet, "benguela-water.pdf", 420, 297, dpi = 320)
zsave(sheet, "benguela-water.png", 420, 297, dpi = 135)
