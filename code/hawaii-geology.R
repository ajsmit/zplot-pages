# zplot version 2.1.0.9018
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
stopifnot(setequal(names(cols), regions$name))
map <- zbasemap(
  bounds = c(162000, 325800, 2066000, 2269400), crs = 32605,
  background = "#E6EFF0"
)
for (name in names(cols)) {
  map <- zlayer(map, regions[regions$name == name, ],
    fill = cols[[name]],
    label = name, colour = "#524038", width_mm = .17
  )
}

# The database records concealment separately from certainty of existence.
fault <- lines$Type == "normal fault"
map <- map |>
  zlayer(lines[lines$Type == "contact", ], colour = "#4A342C66", width_mm = .07) |>
  zlayer(lines[lines$Type == "shoreline", ], colour = "#314950", width_mm = .26) |>
  zlayer(lines[fault & lines$IsCon == "N", ],
    label = "Normal fault",
    colour = "#451D2A", width_mm = .35
  ) |>
  zlayer(lines[fault & lines$IsCon == "Y", ],
    label = "Concealed fault",
    colour = "#451D2A", width_mm = .32, linetype = "dashed"
  ) |>
  znames(regions,
    labels = "name", id = "name", kind = "relief", size = 12,
    offset = rbind("Kīlauea" = c(-5, -2)), leader = FALSE,
    colour = "#302526", halo = "#FAF2DE"
  )
art <- zsheet(map, "Volcanic terrains of Hawaiʻi",
  subtitle = "02     /     GEOLOGY      •      MAP UNITS GROUPED BY VOLCANO",
  accent = "#AA472B", ticks = 25000, scale = 600000, key = "auto",
  caption = "Sherrod et al., USGS SIM 3143   /   doi.org/10.5066/P9YWXT41   •   Fine lines show contacts between map units   •   Faults with certain existence only   •   WGS 84 / UTM 5N"
)
zsave(art, "hawaii-geology.png", 297, 420, dpi = 155)
report <- zsave(art, "hawaii-geology.pdf", 297, 420, dpi = 400, label_report = TRUE)

# Convert panel millimetres to projected metres at the printed scale.
# Compare each name's centre with its region, regardless of placement order.
places <- subset(report, type == "name")
centres <- st_as_sf(
  data.frame(x = 162000 + 600 * places$x_mm, y = 2066000 + 600 * places$y_mm),
  coords = c("x", "y"), crs = 32605
)
inside <- st_within(centres, regions)
stopifnot(nrow(places) == nrow(regions), all(lengths(inside) == 1))
compact <- function(x) gsub(" ", "", toupper(x))
stopifnot(all(compact(places$label) == compact(regions$name[unlist(inside)])))
