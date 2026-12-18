# zplot version 2.1.0.9020
# Earth in relief | A3 landscape
# Adapted from the RPRMakie earth_topography.jl example.
# https://docs.makie.org/stable/explanations/backends/rprmakie#Advanced-custom-material-earth_topography.jl
library(zplot)
library(grid)
# Later development versions provide the scene functions in zplot3d.
if (!"zobjects" %in% getNamespaceExports("zplot")) library("zplot3d")

read_earth <- function(path) {
  if (!file.exists(path)) {
    url <- "https://raw.githubusercontent.com/MakieOrg/Makie.jl/8bb5a760ca97f41efbf11278af8c93df6ab0bc68/RPRMakie/examples/ETOPO1_halfdegree.nc"
    path <- tempfile(fileext = ".nc")
    download.file(url, path, mode = "wb")
  }
  stopifnot(digest::digest(file = path, algo = "sha256") ==
              "4f4e7bc175f1212072a894749f33c02233c4e86450f6cebb921fc65525a0c846")
  f <- ncdf4::nc_open(path)
  on.exit(ncdf4::nc_close(f))
  list(x = ncdf4::ncvar_get(f, "lon"), y = ncdf4::ncvar_get(f, "lat"),
       z = ncdf4::ncvar_get(f, "ETOPO1avg"))
}
earth <- read_earth("ETOPO1_halfdegree.nc")
z <- earth$z
stopifnot(identical(dim(z), c(720L, 360L)), all(range(z) == c(-8817, 5698)))
h <- (z - min(z)) / diff(range(z))
threshold <- 0.7
cutoff <- ceiling(min(z) + threshold * diff(range(z)))

# The original scene uses one horizontal unit per degree and 20 vertical
# units between the lowest and highest cell means. Latitude decreases by row
# in the displayed image and by column in the NetCDF matrix.
xyz <- cbind(rep(earth$x, ncol(z)), rep(earth$y, each = nrow(z)), 20 * c(h))
id <- matrix(seq_along(z), nrow(z))
a <- c(id[-nrow(z), -ncol(z)])
faces <- rbind(cbind(a, a + 1L, a + 721L), cbind(a, a + 721L, a + 720L))
eye <- c(3, -300, 300)
distance <- sqrt(sum(eye^2))

# Estimate how much of the sky is visible in each direction. Wrap longitude
# at the date line and stop at the first and last latitude bands.
nearby <- function(m, i, j) {
  rows <- (seq_len(nrow(m)) - 1L + i) %% nrow(m) + 1L
  cols <- pmax(1L, pmin(ncol(m), seq_len(ncol(m)) + j))
  m[rows, cols]
}
sky <- 0
for (angle in (0:15) * pi / 8) {
  slope <- 0
  for (r in c(1:4, 6, 9, 14, 22)) {
    i <- round(r * cos(angle))
    j <- round(r * sin(angle))
    slope <- pmax(slope, 40 * (nearby(h, i, j) - h) / sqrt(i^2 + j^2))
  }
  sky <- sky + 1 / (1 + slope^2) / 16
}

# Shade the slopes from the north. Use the distance to the lamp for the
# fall in light intensity and add a cool reflection on slopes facing the eye.
normalise <- function(v) v / sqrt(rowSums(v^2))
dx <- 20 * (nearby(h, 1, 0) - nearby(h, -1, 0))
dy <- 20 * (nearby(h, 0, -1) - nearby(h, 0, 1))
normal <- normalise(cbind(-c(dx), -c(dy), 1))
lamp <- -sweep(xyz, 2, c(0, 100, 100))
light <- normalise(lamp)
view <- normalise(-sweep(xyz, 2, eye))
shine <- pmax(0, rowSums(normal * normalise(light + view)))^28
lit <- pmax(0, rowSums(normal * light)) * 10000 / rowSums(lamp^2)
shade <- (0.128 + 0.86 * lit) * (0.28 + 0.72 * sky)
ramp <- colorRamp(c("#131216", "#353034", "#C6C6CA", "#F3D4D2", "#804047", "#5C252E"))
# Use a two-dimensional palette. The horizontal coordinate is relative
# elevation, the vertical coordinate is illumination. zplot interpolates
# both quantities across the triangles before applying the colour scale.
level <- (0:2047) / 2047
base <- ramp(pmin(1, pmax(0, (level - .11) / .75))) / 255
# Centre the colour transition on the original elevation threshold.
weight <- pmin(1, pmax(0, .5 + (level - threshold) / .024))
texture <- array(0, c(256, length(level), 3))
for (i in 1:3) {
  diffuse <- outer(seq(1.6, 0, length.out = 256), base[, i])
  bright <- pmin(1, diffuse + outer(rep(1, 256), level^2 * c(4, .66, .48)[i]))
  texture[, , i] <- pmin(1, diffuse + sweep(bright - diffuse, 2, weight, "*") + c(.008, .008, .012)[i])
}
uv <- cbind(c(h), pmin(1, c(shade + .085 * shine * sky) / 1.6))

# Render three overlapping squares with the same perspective. A horizontal
# shift proportional to camera depth keeps the projected shift constant.
# Retain the central strip from each square for a continuous print raster.
strip <- function(offset, pixels = 2340L) {
  span <- 304
  right <- normalise(matrix(c(-eye[2], eye[1], 0), 1))
  depth <- 1 - c(xyz %*% eye) / distance^2
  points <- xyz - outer(depth * offset * span / 3, c(right))
  mesh <- zobjects(points = points, faces = faces, values = c(z), texture = texture, uv = uv)
  scene <- zcamera(mesh, atan2(eye[1], eye[2]) * 180 / pi, asin(eye[3] / distance) * 180 / pi,
                   target = c(0, 0, 0), distance = distance, fit = span * .39)
  # At ten pixels per mm the scene has 15 pixels of side padding.
  capture <- ragg::agg_capture(pixels + 30, pixels + 20, res = 254, background = "#100F13")
  on.exit(dev.off())
  zdraw(scene, dpi = 254)
  im <- capture(native = TRUE)
  width <- round(pixels / (3 * .39))
  first <- (ncol(im) - width) / 2
  matrix(as.integer(im), nrow = nrow(im), byrow = TRUE)[10 + seq_len(pixels), first + seq_len(width)]
}
panorama <- do.call(cbind, lapply(-1:1, strip))
# nativeRaster stores the pixels in row order.
relief <- t(panorama)
dim(relief) <- dim(panorama)
class(relief) <- "nativeRaster"
png::writePNG(relief, "earth-relief-panorama.png", dpi = 6000 * 25.4 / 420)

# The parallel through the deepest cell gives an independent scale in metres.
latitude <- earth$y[which(z == min(z), arr.ind = TRUE)[1, 2]]
section <- z[, earth$y == latitude]
paper <- "#151317"
ivory <- "#F8EFE3"
pearl <- "#D7CAD0"
coral <- "#FF8069"
mm <- function(x) unit(x, "mm")
label <- function(text, x, y, size, col = ivory, face = 1, just = "left", family = "sans") {
  grid.text(text, mm(x), mm(y), just = c(just, "centre"),
            gp = gpar(fontfamily = family, fontface = face, fontsize = size, col = col))
}
rule <- function(x, y, x1, y1, col, width = .5) {
  grid.segments(mm(x), mm(y), mm(x1), mm(y1), gp = gpar(col = col, lwd = width))
}

poster <- zcompose(relief, function(image, dpi) {
  grid.rect(gp = gpar(fill = paper, col = NA))
  label("G L O B A L    T O P O G R A P H Y", 16, 282, 12, coral, 2)
  label("Earth in relief", 15, 262, 79, family = "serif")
  label("The view looks north across land and seabed.", 245, 278, 17)
  label("Heights and depths are exaggerated.", 245, 269, 17)
  rule(245, 256, 252, 256, coral, 4)
  label(sprintf("Mean elevation of %s m or higher", format(cutoff, big.mark = ",")),
        256, 256, 14, coral, 2)
  grid.raster(image, mm(210), mm(157), width = mm(420), height = mm(163.8))

  # Trace the cell means from west to east, shading the ground below the line.
  label(sprintf("Elevation along %.2f°S", abs(latitude)), 16, 63, 24, family = "serif")
  label("0.5° GRID   /   METRES ABOVE AND BELOW SEA LEVEL", 404, 63, 11, pearl, 2, "right")
  X <- function(lon) 31 + (lon + 180) * 373 / 360
  Y <- function(m) 43 + m * .00235
  x <- X(earth$x)
  y <- Y(section)
  grid.polygon(mm(c(x[1], x, tail(x, 1))), mm(c(20, y, 20)),
               gp = gpar(fill = "#43343B", col = NA))
  levels <- c(-8000, -4000, 0, 4000)
  rule(31, Y(levels), 404, Y(levels), c("#726269", "#726269", "#BAA8A3", "#534A50"))
  label(c("−8,000", "−4,000", "0", "4,000"), 28, Y(levels), 11, pearl, just = "right")
  ticks <- seq(-180, 180, 60)
  rule(X(ticks), 20, X(ticks), 54, "#E2CDD52D")
  label(c("180°", "120°W", "60°W", "0°", "60°E", "120°E", "180°"),
        X(ticks), 16, 11, pearl, just = "centre")
  grid.lines(mm(x), mm(y), gp = gpar(col = "#F3DCD2", lwd = 1.35))
  pushViewport(viewport(y = mm(Y(cutoff)), height = mm(55 - Y(cutoff)),
                        just = c("centre", "bottom"), clip = "on"))
  grid.lines(mm(x), mm(y - Y(cutoff)), gp = gpar(col = coral, lwd = 2.5))
  popViewport()
  label(c("Pacific Ocean", "South Atlantic", "Indian Ocean"), X(c(-128, -23, 80)),
        39.5, 12, pearl, 3, "centre", "serif")
  label(c("Andes", "Southern Africa", "Australia"), X(c(-80, 23, 135)),
        c(49, 49.8, 48.5), 12, ivory, 2, "centre")
  rule(16, 11.5, 404, 11.5, "#68545B")
  label("NOAA ETOPO1   /   Amante & Eakins (2009)     ·     Half-degree means by Ulrich Weber",
        16, 6.5, 10.5, pearl)
  label("Drawn in R with zplot     ·     Adapted from RPRMakie", 404, 6.5, 10.5, pearl, just = "right")
})
zsave(poster, "earth-relief.pdf", 420, 297, dpi = 360)
zsave(poster, "earth-relief.png", 420, 297, dpi = 144)
