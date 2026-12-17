# zplot version 2.1.0.9017
# The margins of the Caribbean
# Compare the shallow banks around the Bahamas with the deep basins south of
# Cuba. Each colour represents a range of depths. The depth contours have been
# simplified for mapping at this scale, so small reefs and other hazards are
# missing and the map is unsuitable for navigation.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
sea <- zearth_data(10,
  layers = c("land", "coast"), depths = c(200, 1000, 3000, 5000, 7000),
  cache = cache, download = TRUE
)
p <- zbasemap(projection = "mercator", extent = c(-90, -59, 9, 28), coast = FALSE, graticule = FALSE) |>
  zearth(sea, colours = c(
    ocean = "#BFECE2", depth200 = "#78CFCA", depth1000 = "#3F9EB5",
    depth3000 = "#245B83", depth5000 = "#152F54", depth7000 = "#0B1934", land = "#FAEDD2"
  )) |>
  znames(c(-79, -71, -66.5, -77.4), c(21.7, 19, 18.2, 25.3), c("Cuba", "Hispaniola", "Puerto Rico", "Bahamas"), size = 9) |>
  zframe(interval = 1, label_interval = 5, width_mm = 1)
fig <- zfigure(p,
  title = "The margins of the Caribbean", font = 12,
  subtitle = "02    /    Continental shelves, banks and trenches",
  caption = "Natural Earth, 1:10 million. Generalised SRTM Plus bathymetry. Mercator projection. Unsuitable for navigation."
)

zsave(fig, "m02.png", 168, 133, dpi = 242)
zsave(fig, "m02.pdf", 168, 133, dpi = 600)
