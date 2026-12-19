# Prepare the data (base R and terra)
# Simulated water depths in metres
file <- tempfile(fileext = ".tif")
grid <- terra::rast(nrows = 30, ncols = 40, crs = "EPSG:32734",
                    xmin = 250000, xmax = 254000, ymin = 6230000, ymax = 6233000)
grid <- 5 + terra::init(grid, "row") * 2 + terra::init(grid, "col")
names(grid) <- "depth"
terra::writeRaster(grid, file)

# Draw the figure (zplot)
depth <- zmap_data(file, units = "m", date = "2025", attribution = "Simulated survey")
zmap_sources(depth)[, c("date", "attribution")]
zplot(depth)
