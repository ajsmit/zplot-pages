# zplot version 2.1.0.9038
# The seasonal contrast at sea
# How much warmer is the sea in July than in January? We subtract January from
# July in each ocean cell. The colours change from one hemisphere to the other
# because the seasons are opposite. Keep in mind that this is a difference
# between two months. It does not show a long-term trend, and the full annual
# range may be larger.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
fetch <- function(field) {
  ocean <- field == "sst"
  dataset <- if (ocean) "noaa.ersst.v5" else "ncep.reanalysis.derived/pressure"
  url <- sprintf("https://psl.noaa.gov/thredds/fileServer/Datasets/%s/%s.mon.ltm.1991-2020.nc", dataset, field)
  f <- file.path(cache, paste0(field, ".nc"))
  if (!file.exists(f)) download.file(url, f, mode = "wb")
  hash <- if (ocean) "b4f20ecfbf5e4c9276ff9e72adbf6205663e9efd64a3b1e74a0fcd2b3c72e99f" else
    "8fe6765d70e72bd99ff97dfb62c78cec69b274d3b0431f2dd8792b6bedd8496d"
  stopifnot(digest::digest(file = f, algo = "sha256") == hash)
  f
}
f <- fetch("sst")
month <- function(i) zplot(f, variable = "sst", index = list(time = i))
a <- month(1)
b <- month(7)
stopifnot(identical(a$x, b$x), identical(a$y, b$y))
p <- zmap(b$z - a$z, coords = list(lat = a$y, lon = a$x),
  limits = c(-20, 20), cmap = "anomaly",
  projection = "robinson", central_longitude = 160, coast = FALSE,
  interpolate = "bilinear", graticule = FALSE, border = FALSE) |>
  zlabels(label = "July minus January (°C)") |>
  zearth(scale = 50, layers = c("land","coast"), cache = cache, download = TRUE,
         colours = c(land = "#F4F0E8", coast = "#827C70"), key = FALSE)
fig <- zfigure(p, title = "The seasonal contrast at sea", font = 12,
  subtitle = "01    /    Sea surface temperature     ·     Pacific centre     ·     1991–2020",
  caption = "NOAA ERSST v5, 2° grid. Bilinear display. Grey marks missing values. Natural Earth, 1:50 million. Robinson projection.")

zsave(fig, "m01.png", 168, 133, dpi = 242)
zsave(fig, "m01.pdf", 168, 133, dpi = 600)
