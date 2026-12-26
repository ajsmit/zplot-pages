# zplot version 2.1.0.9037
# Table Mountain and Devil's Peak, Cape Town. North is at the top.
# Elevations in metres from Mapzen Terrain Tiles, accessed 15 December 2026.
# Global SRTM and GMTED2010 terrain data courtesy of the U.S. Geological Survey.
# https://registry.opendata.aws/terrain-tiles/
# https://github.com/tilezen/joerd/blob/master/docs/formats.md
library(zplot)

tile <- "terrarium-12-2257-2459.png"
url <- "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/12/2257/2459.png"
if (!file.exists(tile)) download.file(url, tile, mode = "wb", quiet = TRUE)
# Check the source tile before decoding the elevation values.
stopifnot(identical(digest::digest(file = tile, algo = "sha256"),
                    "8e67965156f15f29a88df32da2711a1d31c496dec2f8b422d8e52957d3b5afe9"))
rgb <- png::readPNG(tile) * 255
stopifnot(identical(dim(rgb), c(256L, 256L, 3L)))
height <- rgb[,,1] * 256 + rgb[,,2] + rgb[,,3] / 256 - 32768
# The tile starts in the north. Reverse the selected rows for zplot.
height <- height[89:10, 46:245]

# Approximate ground spacing at the centre of the Web Mercator crop.
latitude <- atan(sinh(pi * (1 - 2 * (2459 + 49/256) / 4096)))
step <- 2 * pi * 6378137 * cos(latitude) / (256 * 4096)
coords <- list(northing = seq_len(nrow(height)) * step,
               easting = seq_len(ncol(height)) * step)
field <- zplot(height, coords = coords, x = "easting", aspect = "equal") |>
  zdeclare(units = "m")
smooth <- zsmooth(field, width = .85)

# Interpolate the smoothed surface for drawing at a finer page resolution.
refine <- function(v) spline(v, n = length(v)*4, method = "natural")$y
surface <- apply(t(apply(smooth$z, 1, refine)), 2, refine)
xy <- lapply(coords, function(v) seq(min(v), max(v), length.out = 4*length(v)))
levels <- seq(100, 1060, 20)
index <- seq(100, 1000, 100)
terrain <- zplot(surface, coords = xy, x = "easting", family = "sans", contours = levels, index_contours = index,
                 contour_colour = ifelse(levels %in% index, "#252525CC", "#333333A6"),
                 contour_width_mm = 0.07673, index_width_mm = 0.15081, contour_size = 6.3,
                 contour_labels = function(z) ifelse(z %in% index,
                     paste(format(z, big.mark = ",", trim = TRUE), "m"), "")) |>
  zdeclare(units = "m") |>
    zrelief(curved = TRUE, repeat_mm = 125, halo = "white",
            label_colour = "#161616", label_face = "bold")

# Illuminate the slopes from the north-west and draw the contours above.
shade <- zterrain(terrain, "relief", azimuth = 315, altitude = 44)
shade$palette <- gray.colors(256, start = .40, end = 1, gamma = 1.8)
shade$limits <- c(0, .91)
fig <- zcompose(list(terrain = terrain, shade = shade), function(data, dpi) {
    zdraw(data$terrain, dpi = dpi, bare = TRUE,
          underlay = function(p) zdraw(data$shade, dpi = dpi, bare = TRUE))
})
zsave(fig, "cape-relief.png", 200, 80, dpi = 254)
zsave(fig, "cape-relief.pdf", 200, 80, dpi = 350)
