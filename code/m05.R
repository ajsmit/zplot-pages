# zplot version 2.1.0.9012
# Waterways of the lower Amazon
# Trace the main channel from the confluence near Manaus to the Atlantic. All of
# the rivers are drawn with the same line width, although the amount of water
# that they transport differs greatly. The map shows where the rivers are and
# tells us nothing about their discharge.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
p <- zbasemap(projection = "mercator", extent = c(-66, -46, -9, 4), coast = FALSE, graticule = FALSE) |>
  zearth(
    scale = 10, layers = c("land", "rivers", "lakes", "coast"), cache = cache, download = TRUE, key = FALSE,
    colours = c(land = "#F5F0DE", rivers = "#076988", lakes = "#57A8BC", ocean = "#C2E6ED", coast = "#3B7475"),
    width_mm = c(rivers = .37)
  ) |>
  zsymbol(c(-60.02, -54.71, -48.49, -51.07), c(-3.12, -2.44, -1.46, .03), "station", 2.4, fill = "#B94221") |>
  znames(c(-60.02, -54.71, -48.49, -51.07), c(-3.12, -2.44, -1.46, .03),
    c("Manaus", "Santarém", "Belém", "Macapá"),
    size = 11, offset = matrix(rep(c(0, 5), 4), ncol = 2, byrow = TRUE)
  ) |>
  zframe(interval = 1, label_interval = 4, width_mm = .8)
fig <- zfigure(p,
  title = "Waterways of the lower Amazon", font = 12,
  subtitle = "05    /    Channels, lakes and selected cities in northern Brazil",
  caption = "Natural Earth, 1:10 million. Red dots indicate approximate city centres. Mercator projection."
)

zsave(fig, "m05.png", 168, 133, dpi = 242)
zsave(fig, "m05.pdf", 168, 133, dpi = 600)
