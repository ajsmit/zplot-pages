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

# Retain the original attribution to a volcano, including the spelling.
regions <- island("regions")
lines <- island("lines")
cols <- c(
  "Kohala" = "#8FC0AE", "Mauna Kea" = "#ECCB81", "Hualālai" = "#B5A7C9",
  "Mauna Loa" = "#D98869", "Kīlauea" = "#93B8D1"
)

# Keep elevations above and below the geoid in a single grid.
file <- file.path(folder, "hawaii-height.tif")
if (!file.exists(file)) {
  file <- file.path(Sys.getenv("ROOT"), "data", "hawaii-height.tif")
  if (!file.exists(file)) {
    file <- tempfile(fileext = ".tif")
    download.file("https://ajsmit.github.io/zplot-pages/data/hawaii-height.tif", file, mode = "wb")
  }
  stopifnot(digest::digest(file = file, algo = "sha256") ==
    "69c6140cd23480dd22b17acd996ba1eda4fc14e064ab6955dabcee7c437ae2e0")
}
height <- zmap_data(file, crs = 32605, units = "m", attribution = "NOAA ETOPO 2022")
ramp <- c(
  colorRampPalette(c("#1D4968", "#558E9F", "#BEDCD8", "#F0EDCE"))(128),
  rep("#F3EFE2", 128)
)
map <- zplot(height,
  cmap = ramp, limits = c(-6000, 6000),
  interpolate = "bilinear", aspect = "equal"
) |>
  zrelief(shade = "tint", exaggeration = 4, strength = .9)
map <- zlayer(map, regions,
  id = "volcanoes", feature = "name",
  fill_by = "name", scale = cols, alpha = .68,
  colour = "#503932", width_mm = .14
)
fault <- lines$Type == "normal fault"
map <- map |>
  zlayer(lines[lines$Type == "shoreline", ], colour = "#283C3C", width_mm = .24) |>
  zlayer(lines[fault & lines$IsCon == "N", ],
    colour = "#652034", width_mm = .32,
    label = "Normal fault"
  ) |>
  zlayer(lines[fault & lines$IsCon == "Y", ],
    colour = "#652034", width_mm = .32,
    label = "Concealed fault", linetype = "dashed"
  ) |>
  znames(regions,
    labels = "name", id = "name", kind = "relief", size = 11,
    offset = rbind(Kohala = c(-2, 5)),
    colour = "#302526", halo = "#FAF2DE", leader = FALSE
  )

# Describe the route once. The profile and printed map use the same vertices.
section <- zprofile(map,
  x = c(145000, 340000), y = c(2200000, 2110000),
  spacing = 500, datum = "EGM2008", exaggeration = 5,
  layers = c("volcanoes", "Normal fault", "Concealed fault")
)
print(section$intersections)
print(range(section$transect$value))

art <- zsheet(map, "Across the island of Hawaiʻi",
  profile = section,
  subtitle = "03     /     VOLCANIC TERRAIN      •      SURFACE PROFILE AND FAULT TRACES",
  ticks = 25000, key = "auto", scale = 800000, profile_mm = 94,
  accent = "#9A4326",
  caption = "NOAA ETOPO 2022   /   500 m grid    •    Sherrod et al., USGS SIM 3143    •    WGS 84 / UTM 5N    •    Fault crossings have solid ticks. Open circles mark concealed faults."
)
zsave(art, "hawaii-profile.png", 297, 420, dpi = 155)
proof <- zsave(art, "hawaii-profile.pdf", 297, 420, dpi = 400, layout_report = TRUE)

# Check printed separations in millimetres on the actual A3 sheet.
print(subset(proof$profiles, crowded))
print(zenlarge(section, 210, 180)$candidates)

# Review two ranges in kilometres from A at the intended export size.
for (name in c("east", "west")) {
  bounds <- if (name == "east") c(119, 130) else c(65, 73)
  trial <- zenlarge(section, 210, 180, x = bounds)
  print(trial$candidates)
  pair <- zenlarge(section, x = bounds, approve = TRUE)
  file <- paste0("hawaii-profile-", name)
  report <- zsave(pair, paste0(file, ".pdf"), 210, 180, layout_report = TRUE)
  print(subset(report$profiles, panel == 2))
  zsave(pair, paste0(file, ".png"), 210, 180, dpi = 200)
}
