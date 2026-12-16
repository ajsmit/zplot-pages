# zplot version 2.1.0.9002
# Earthquakes beneath the Fiji region
# Do deep and shallow earthquakes occur in the same places? We divide the events
# in the quakes dataset into three depth classes and draw them on maps with the
# same extent, across the 180° meridian. The counts describe only the events in
# this dataset, so we cannot use them to calculate the number of earthquakes per
# year.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
coast <- zearth_data(10, layers = c("land", "coast"), cache = cache, download = TRUE)
groups <- cut(quakes$depth, c(0, 70, 300, Inf), right = FALSE)
stopifnot(!anyNA(groups))
one <- function(i) {
  q <- quakes[as.integer(groups) == i, ]
  title <- paste(c("Less than 70 km", "70 to <300 km", "300 km or deeper")[i], " / ", nrow(q))
  zbasemap(
    projection = "mercator", extent = c(164, 190, -40, -9), central_longitude = 180,
    coast = FALSE, graticule = FALSE, title = title
  ) |>
    zearth(coast, colours = c(land = "#CDD9CE", ocean = "#F3F7F7", coast = "#68807C"), key = FALSE) |>
    zlayer(q,
      source_crs = 4326, x = "long", y = "lat", colour = "white", fill = c("#B64729", "#007873", "#453674")[i],
      size_mm = 2.25, width_mm = .1, alpha = .82
    ) |>
    zframe(interval = 5, label_interval = 10, style = "plain", grid = TRUE)
}
fig <- zfigure(one(1), one(2), one(3),
  ncol = 3, font = 10,
  title = "Earthquakes beneath the Fiji region", subtitle = "04    /    Focal depth and number of events",
  caption = "R datasets, quakes. Each point locates one epicentre. Natural Earth, 1:10 million. Mercator projection centred on 180°."
)

zsave(fig, "m04.png", 180, 124, dpi = 225)
zsave(fig, "m04.pdf", 180, 124, dpi = 600)
