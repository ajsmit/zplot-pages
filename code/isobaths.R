# zplot version 2.1.0.9034
# Sherrod et al., USGS. https://doi.org/10.3133/sim3143 and https://doi.org/10.5066/P9YWXT41
library(zplot)
library(sf)

# To use a local rebuild, set ZPLOT_HAWAII to the output of hawaii-build.R.
folder <- Sys.getenv("ZPLOT_HAWAII")
if (!nzchar(folder)) {
  bundle <- "hawaii-maps.zip"
  if (!file.exists(bundle)) bundle <- file.path(Sys.getenv("ROOT"), "data", basename(bundle))
  if (!file.exists(bundle)) {
    bundle <- tempfile(fileext = ".zip")
    download.file("https://ajsmit.github.io/zplot-pages/data/hawaii-maps.zip", bundle, mode = "wb")
  }
  stopifnot(digest::digest(file = bundle, algo = "sha256") ==
    "a2bd4766fd1a5b944cc398b92c01116058f64652bb2860dd284b8c3c01a5baf5")
  folder <- tempfile()
  unzip(bundle, exdir = folder)
}
island <- function(layer) {
  zmap_data(file.path(folder, "island.gpkg"), layer,
    crs = 32605,
    attribution = "Sherrod et al., USGS, doi:10.5066/P9YWXT41"
  )
}

# NOAA ETOPO 2022 surface elevations, converted to positive depths in metres.
# https://www.ncei.noaa.gov/products/etopo-global-relief-model
depth <- zmap_data(file.path(folder, "depth.tif"),
  crs = 32605,
  units = "m", attribution = "NOAA ETOPO 2022, 15 arc seconds"
)
land <- island("land")
map <- zplot(depth, aspect = "equal", missing = "#F4ECD7") |>
  zdepth_bands(c(200, 500, 1000, 2000, 3000, 4000, 5000),
    datum = "EGM2008", positive = "down", index_contours = c(1000, 3000, 5000)
  ) |>
  zrelief(curved = TRUE, label_colour = "#143954", halo = "#EFF9F2", repeat_mm = 125) |>
  zlayer(land, fill = "#F4ECD7", colour = "#244F57", width_mm = .22, generalise_mm = .14) |>
  znames(245000, 2170000, "Hawaiʻi",
    kind = "relief", size = 21,
    offset = matrix(c(0, 0), 1), colour = "#89684D", halo = "#F4ECD7"
  ) |>
  znames(150000, 2308000, "Maui",
    kind = "relief", size = 14,
    offset = matrix(c(0, 0), 1), colour = "#89684D", halo = "#F4ECD7"
  )
sheet <- zsheet(map, "Depth around Hawaiʻi",
  subtitle = "04     /     NORTH PACIFIC     •     DEPTH INTERVALS",
  accent = "#157D83", ticks = 50000, scale = 1000000, key = "auto",
  caption = "NOAA ETOPO 2022   /   500 m grid   •   Land from Sherrod et al., USGS   •   WGS 84 / UTM 5N   •   For regional study only"
)
proof <- zsave(sheet, "isobaths.pdf", 297, 420, layout_report = TRUE)
print(proof$coastlines)
zsave(sheet, "isobaths.png", 297, 420, dpi = 155)

# Repeat the measurement on A4 with the original grid and geometry.
small <- zsheet(map, "Depth around Hawaiʻi",
  subtitle = "04     /     NORTH PACIFIC", accent = "#157D83",
  ticks = 50000, scale = 1600000, key = "auto",
  caption = "NOAA ETOPO 2022   •   Sherrod et al., USGS   •   WGS 84 / UTM 5N   •   For regional study only"
)
second <- zsave(small, "isobaths-A4.pdf", 210, 297, layout_report = TRUE)
print(second$coastlines)
stopifnot(
  second$coastlines$original == proof$coastlines$original,
  second$coastlines$drawn < proof$coastlines$drawn
)
