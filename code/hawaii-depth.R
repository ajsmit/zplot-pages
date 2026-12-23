# zplot version 2.1.0.9035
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
levels <- seq(250, 5750, 250)
index <- seq(1000, 5000, 1000)
sea <- c("#F2F6DC", "#AFE1CB", "#69C7BA", "#309CAF", "#287594", "#21496E", "#132847")
map <- zplot(depth,
  aspect = "equal", cmap = sea, limits = c(0, 6000),
  missing = "#F4ECD7", interpolate = "bilinear",
  contours = levels, index_contours = index, contour_size = 7.5,
  contour_colour = ifelse(levels %in% index, ifelse(levels < 3000, "#103D58CC", "#CCF3F6AB"), ifelse(levels < 3000, "#103D5877", "#CCF3F64D")),
  contour_width_mm = 0.05292, index_width_mm = 0.10319,
  contour_labels = function(v) ifelse(v %in% index, paste(v, "m"), "")
) |>
  zlabels(label = "Depth (m)") |>
  zrelief(
    shade = "tint", positive = "down", exaggeration = 4, strength = .8,
    curved = TRUE, repeat_mm = 120, label_face = "bold",
    label_colour = "#15314A", halo = "#EFF9F2"
  ) |>
  zlayer(island("land"), fill = "#F4ECD7", colour = "#244F57", width_mm = .22) |>
  znames(245000, 2170000, "Hawaiʻi",
    kind = "relief", size = 21,
    offset = matrix(c(0, 0), 1), colour = "#89684D", halo = "#F4ECD7"
  ) |>
  znames(150000, 2308000, "Maui",
    kind = "relief", size = 14,
    offset = matrix(c(0, 0), 1), colour = "#89684D", halo = "#F4ECD7"
  )
art <- zsheet(map, "The submarine flanks of Hawaiʻi",
  subtitle = "01     /     NORTH PACIFIC      •      ISOBATHS EVERY 250 m",
  accent = "#157D83", ticks = 50000, scale = 1000000, key = "auto",
  caption = "NOAA ETOPO 2022   /   500 m grid   •   Depth below EGM2008   •   Relief exaggerated 4×   •   Land from Sherrod et al., USGS   •   WGS 84 / UTM 5N   •   For regional study only"
)
zsave(art, "hawaii-depth.png", 297, 420, dpi = 155)
report <- zsave(art, "hawaii-depth.pdf", 297, 420, dpi = 400, label_report = TRUE)

# Check coverage of the index contours at the intended print size.
labels <- subset(report, type == "contour")
print(table(labels$label, labels$status))
print(table(labels$reason[labels$status == "skipped"]))
stopifnot(all(paste(index, "m") %in% labels$label[labels$status == "placed"]))
