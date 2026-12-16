# Use the same NOAA ETOPO 2022 surface tile as hawaii-build.R.
# https://www.ncei.noaa.gov/products/etopo-global-relief-model
# Retain signed elevations on both sides of the shoreline.
if (!file.exists("etopo.tif")) {
  download.file(paste0("https://www.ngdc.noaa.gov/mgg/global/relief/ETOPO2022/data/",
                       "15s/15s_surface_elev_gtif/ETOPO_2022_v1_15s_N30W165_surface.tif"),
                "etopo.tif", mode = "wb")
}
stopifnot(digest::digest(file = "etopo.tif", algo = "sha256") ==
  "8265ec91d7db7644d227374afe91d23662203a4eb3fd580626b3f7d3d27dc85c")
grid <- terra::rast(xmin = 134000, xmax = 352000, ymin = 2068000, ymax = 2264000,
                    resolution = 500, crs = "EPSG:32605")
tile <- terra::crop(terra::rast("etopo.tif"), terra::ext(-158, -153, 17, 22))
height <- terra::project(tile, grid, method = "bilinear")
names(height) <- "elevation"
terra::units(height) <- "m"
terra::writeRaster(height, "hawaii-height.tif", overwrite = TRUE)
