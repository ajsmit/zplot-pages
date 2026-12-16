# Run in a new directory with sf, terra and digest. The source downloads
# cover the Hawaiian Islands. The output covers the Island of Hawai'i.
# NOAA ETOPO 2022 https://www.ncei.noaa.gov/products/etopo-global-relief-model
# Sherrod et al. https://doi.org/10.3133/sim3143 and https://doi.org/10.5066/P9YWXT41
library(sf)
fetch <- function(url, path, checksum) {
  if (!file.exists(path)) download.file(url, path, mode = "wb")
  stopifnot(digest::digest(file = path, algo = "sha256") == checksum)
}
fetch(paste0("https://www.ngdc.noaa.gov/mgg/global/relief/ETOPO2022/data/",
             "15s/15s_surface_elev_gtif/ETOPO_2022_v1_15s_N30W165_surface.tif"),
      "etopo.tif", "8265ec91d7db7644d227374afe91d23662203a4eb3fd580626b3f7d3d27dc85c")
fetch(paste0("https://www.sciencebase.gov/catalog/file/get/60df56d5d34ed15aa3b8a39c",
             "?f=__disk__68%2Fb9%2F0f%2F68b90f223e4d4bbcd04c7b725b5757a2e1cb46bb"),
      "hawaii.zip", "246edf14b6048de1e9516d0ec7c695fcc9595605e7abd570042dcc296c2378c7")
unzip("hawaii.zip", exdir = "haw")
island <- function(name) {
  a <- st_read(Sys.glob(paste0("haw/*/GM_", name, ".shp")), quiet = TRUE)
  st_transform(a[grepl("^Hawai", a$Island), ], 32605)
}

# Each grid cell spans 500 m. The sign change gives positive depths.
# Crop before projection to limit memory use. Retain a margin around the sheet.
target <- terra::rast(xmin = 110000, xmax = 383000, ymin = 2000000, ymax = 2339000,
                      resolution = 500, crs = "EPSG:32605")
elevation <- terra::crop(terra::rast("etopo.tif"), terra::ext(-158, -153, 17, 22))
depth <- -terra::project(elevation, target, method = "bilinear")
depth[depth <= 0] <- NA
names(depth) <- "depth"
terra::units(depth) <- "m"
terra::writeRaster(depth, "depth.tif", overwrite = TRUE)
print(terra::minmax(depth))

# Preserve the unit boundaries separately so the colour regions need no
# individual outlines. Repair invalid geometry before dissolving by volcano.
units <- island("MapUnitPolys")
bad <- !st_is_valid(units)
print(units$MUPs_ID[bad])
st_geometry(units)[bad] <- st_make_valid(st_geometry(units)[bad])
regions <- aggregate(units["Volcano"], list(name = units$Volcano), head, n = 1)["name"]
stopifnot(all(st_is_valid(regions)), nrow(regions) == 5)
st_write(regions, "island.gpkg", "regions", delete_layer = TRUE)
lines <- island("ContactsAndFaults")
lines <- lines[lines$ExiConf == "certain" & lines$Type != "water boundary",
               c("CAFs_ID", "Type", "IsCon")]
print(table(lines$Type, lines$IsCon))
st_write(lines, "island.gpkg", "lines", delete_layer = TRUE)
# The northern part of the large sheet also includes Maui and Kaho'olawe.
# Use the same polygon source for land on both sides of the channel.
raw <- st_read(Sys.glob("haw/*/GM_MapUnitPolys.shp"), quiet = TRUE)
neighbours <- st_transform(raw[grepl("^(Maui|Kaho|L.na)", raw$Island), ], 32605)
land <- st_union(st_make_valid(st_geometry(neighbours)))
land <- st_union(land, st_union(st_geometry(regions)))
st_write(st_sf(geometry = land), "island.gpkg", "land", delete_layer = TRUE)
zip("hawaii-maps.zip", c("depth.tif", "island.gpkg"))
