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
# Keep the depth key fixed when changing the illumination and the isobaths.
seabed <- zplot(depth, aspect = "equal", missing = "#F8F0DA") |>
  zdepth_bands(c(250, 750, 1500, 2500, 3500, 4500, 5250),
    datum = "EGM2008", positive = "down",
    colours = c(
      "#E2F6D6", "#B3E5C9", "#75D0BD", "#4BB7B5",
      "#268FAD", "#22668C", "#244565", "#152C4C"
    ),
    contours = seq(500, 5500, 500), index_contours = c(1000, 2000, 3000, 4000, 5000)
  )
lit <- zrelief(seabed,
  shade = "tint", azimuth = c(265, 305, 345),
  minor_max_scale = 1200000, altitude = 35, exaggeration = 6, strength = .94,
  curved = TRUE, halo = "#EDF9F0", label_colour = "#102E44", repeat_mm = 125
)
stopifnot(identical(lit$z, seabed$z), identical(lit$bands, seabed$bands))

map <- lit |>
  zlayer(land,
    fill = "#F8F0DA", colour = "#334F51", width_mm = .21,
    generalise_mm = .1
  ) |>
  znames(245000, 2170000, "Hawaiʻi",
    kind = "relief", size = 22,
    offset = matrix(c(0, 0), 1), colour = "#866847", halo = "#F8F0DA"
  ) |>
  znames(150000, 2308000, "Maui",
    kind = "relief", size = 14,
    offset = matrix(c(0, 0), 1), colour = "#866847", halo = "#F8F0DA"
  )
sheet <- zsheet(map, "Seafloor relief around Hawaiʻi",
  subtitle = "06     /     NORTH PACIFIC     •     ISOBATHS EVERY 500 m",
  accent = "#126B74", ticks = 50000, scale = 1000000, key = "auto",
  caption = "NOAA ETOPO 2022   /   500 m grid   •   Relief exaggerated 6×   •   Land from Sherrod et al., USGS   •   WGS 84 / UTM 5N   •   For regional study only"
)
labels <- zsave(sheet, "seabed.pdf", 297, 420, dpi = 360, label_report = TRUE)
print(table(labels$label, labels$status))
zsave(sheet, "seabed.png", 297, 420, dpi = 155)


# Use the same panel on a smaller sheet. The six intermediate levels
# disappear, while the five index levels and the depth key remain.
small <- zsheet(map, "Seafloor relief around Hawaiʻi",
  subtitle = "06     /     NORTH PACIFIC     •     ISOBATHS EVERY 1,000 m",
  accent = "#126B74", ticks = 50000, scale = 1600000, key = "auto",
  caption = "NOAA ETOPO 2022   •   Relief exaggerated 6×   •   USGS land   •   WGS 84 / UTM 5N   •   For regional study only"
)
reduced <- zsave(small, "seabed-A4.pdf", 210, 297, dpi = 360, label_report = TRUE)
print(subset(reduced, reason == "map scale"))
index <- as.character(seq(1000, 5000, 1000))
stopifnot(
  !any(labels$reason == "map scale"),
  sum(reduced$reason == "map scale") == 6,
  all(index %in% labels$label[labels$status == "placed"]),
  all(index %in% reduced$label[reduced$status == "placed"])
)
