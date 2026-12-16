# Recreate the terrain window from a USGS 3DEP tile. Use a local tile if available.
library(sf)
file <- "USGS_1M_19_x62y495_ME_MidCoast_2021_B21.tif"
if (!file.exists(file)) {
  Sys.setenv(GDAL_DISABLE_READDIR_ON_OPEN = "EMPTY_DIR")
  file <- paste0("/vsicurl/https://prd-tnm.s3.amazonaws.com/StagedProducts/Elevation/1m/Projects/ME_MidCoast_2021_B21/TIFF/", file)
}
gdal_utils("translate", file, "howard.tif", options = c(
  "-projwin", "627210", "4943030", "627450", "4942810", "-co", "COMPRESS=DEFLATE"))
stopifnot(all(dim(terra::rast("howard.tif")) == c(220,240,1)))
