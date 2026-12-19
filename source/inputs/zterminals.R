# Prepare the data (base R and sf)
# Simulated ferry route in metres
file <- tempfile(fileext = ".gpkg")
xy <- cbind(c(257000, 259000, 264000), c(6236000, 6240000, 6244000))
line <- sf::st_sfc(sf::st_linestring(xy), crs = 32734)
sf::st_write(sf::st_sf(geometry = line), file, layer = "ferry", quiet = TRUE)

# Find the end points (zplot)
route <- zmap_data(file, layer = "ferry")
zterminals(route)
