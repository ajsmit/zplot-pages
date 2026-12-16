# Prepare the Mozambique Channel from NOAA ETOPO 2022.
# https://doi.org/10.25921/fd45-gt74
library(terra)
library(zplot)
src <- "ETOPO_2022_v1_60s_N90W180_surface.tif"
if (!file.exists(src)) {
  url <- "https://www.ngdc.noaa.gov/mgg/global/relief/ETOPO2022/data/60s/60s_surface_elev_gtif/"
  options(timeout = max(1800, getOption("timeout")))
  download.file(paste0(url, src), src, mode = "wb")
}
stopifnot(digest::digest(file = src, algo = "sha256") ==
  "9d27d4b8ea8e76977e2988bca667d7c8fa68b927355feffcddd6b4875a7fd08e")
height <- rast(src)
# Transform horizontal coordinates only. Retain the original EGM2008 heights.
crs(height) <- "EPSG:4326"
metres <- zterrain_grid(height, bounds = c(1460000, 3460000, -3520000, -1000000),
                        resolution = 2000, crs = "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m")
writeRaster(metres, "channel.tif", overwrite = TRUE)
