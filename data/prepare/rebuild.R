# Run in an empty directory with snapshot.sha256 beside this script.
# Place the original city.osm.pbf here for the December 2026 edition.
library(zplot)
library(sf)
options(timeout = max(300, getOption("timeout")))

bounds <- c(249300, 269775, 6224625, 6250050)
detail <- c(260950, 261800, 6242600, 6243250)
margin <- 500
snapshot <- read.table("snapshot.sha256", col.names = c("hash", "file"))
keys <- paste0("12/", sub("_", "/", snapshot$file[-1]))
hashes <- setNames(snapshot$hash[-1], keys)
height <- zelevation(bounds, 32734, resolution = 25, zoom = 12, cache = "tiles",
                     download = TRUE, sha256 = hashes)
city <- "city.osm.pbf"
if (!file.exists(city)) {
  download.file("https://download.bbbike.org/osm/bbbike/CapeTown/CapeTown.osm.pbf",
                city, mode = "wb")
}
# Keep a changed edition separate. Inspect the new source before changing its expected digest.
raw <- zosm(city, bounds, 32734, buffer = margin, sha256 = snapshot$hash[1], date = "2026-12-12")
sea <- zwater(raw$coast, bounds + c(-1, 1, -1, 1) * margin, seed = c(250000, 6240000))

# Select original features at two scales. Apply the size rules before simplification.
n <- raw$network
rail_yard <- n$kind == "rail" & n$name == "" & as.numeric(st_length(n)) < 45
walks <- raw$paths
walks <- walks[walks$kind %in% c("footway", "path") & walks$name != "" &
               !walks$footway %in% c("sidewalk", "crossing") & walks$zlevel == 0, ]
simplify <- function(x, metres) st_simplify(x, preserveTopology = TRUE, dTolerance = metres)
layers <- list(
  ocean = simplify(sea, 1),
  coast = simplify(raw$coast, 1),
  sites = zfeatures(raw$sites, 75000, bounds),
  land = simplify(zfeatures(raw$land, 75000, min_mm2 = 750 / 75^2), 1),
  blocks = zfeatures(raw$buildings, 10000, detail),
  large = zfeatures(raw$buildings, 75000, min_mm2 = 6000 / 75^2),
  streets = zfeatures(n, 10000, detail),
  network = simplify(n[n$kind != "service" & !rail_yard, ], 2),
  trails = simplify(zfeatures(walks, 75000, min_mm = 200 / 75), 2)
)
print(vapply(layers, nrow, integer(1)))
print(table(attr(layers$large, "selection")$reason))
stopifnot(all(vapply(layers, function(x) all(st_is_valid(x)), logical(1))))
if (!dir.create("cape-r")) stop("Choose a new directory before rebuilding.")
terra::writeRaster(height, "cape-r/height.tif", datatype = "FLT4S")
for (key in names(layers)) {
  x <- layers[[key]]
  x <- x[, intersect(c("id", "kind", "name", "zlevel"), names(x))]
  st_write(x, "cape-r/layers.gpkg", layer = key, quiet = TRUE)
}
write.csv(zmap_sources(height), "cape-r/tiles.csv", row.names = FALSE)
write.csv(zmap_sources(raw), "cape-r/features.csv", row.names = FALSE)
