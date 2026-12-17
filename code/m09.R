# zplot version 2.1.0.9017
# The submarine relief of Japan
# Follow the 7,000 m and 8,000 m contours east of Japan. They show the deep
# trenches of the western Pacific. The depths have been simplified, which is
# suitable for a regional map, but small features on the seabed are not shown.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
sea <- zearth_data(10,
  layers = c("land", "coast", "lakes"), depths = c(200, 1000, 3000, 5000, 6000, 7000, 8000),
  cache = cache, download = TRUE
)
p <- zbasemap(projection = "mercator", extent = c(124, 156, 25, 46), coast = FALSE, graticule = FALSE) |>
  zearth(sea, colours = c(
    land = "#F8EBD0", ocean = "#D9F1DE", depth200 = "#99D7CB",
    depth1000 = "#51B4B5", depth3000 = "#2982A4", depth5000 = "#305584", depth6000 = "#323664",
    depth7000 = "#352048", depth8000 = "#1F0D2D"
  )) |>
  znames(c(139.7, 135.5, 141.35, 130.4), c(35.68, 34.7, 43.06, 33.59),
    c("Tokyo", "Osaka", "Sapporo", "Fukuoka"),
    offset = rbind(c(9, -2), c(0, -6), c(-11, 0), c(1, 6)), leader = TRUE, size = 9
  ) |>
  zframe(interval = 2, label_interval = c(8, 4), width_mm = .85)
fig <- zfigure(p,
  title = "The submarine relief of Japan", font = 12,
  subtitle = "09    /    Shelf seas and the western Pacific trench system",
  caption = "Natural Earth, 1:10 million. Generalised SRTM Plus bathymetry. Mercator projection. Unsuitable for navigation."
)

zsave(fig, "m09.png", 168, 133, dpi = 242)
zsave(fig, "m09.pdf", 168, 133, dpi = 600)
