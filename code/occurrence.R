# zplot version 2.1.0.9035
# Urban and industrial ecosystems
# Where has this ecosystem been mapped? Red marks every block of 5 arc minutes
# with at least one urban cell. The source does not record absences, so a block
# without red may still have urban areas.

# Load the packages
library(terra)
library(zplot)

# Download the climate classes of Beck et al. (2023) (only the first time)
if (!file.exists("climate.tif")) {
  download.file(
    "https://data.naturalcapitalalliance.stanford.edu/download/global/koppen_geiger_climatezones/koppen_geiger_climatezones_1991_2020_1km.tif",
    destfile = "climate.tif", mode = "wb"
  )
}
climate <- rast("climate.tif")

# Download the ecosystem map of Keith et al. (2020) (only the first time)
if (!file.exists("urban.tar.bz2")) {
  download.file(
    "https://zenodo.org/records/4018314/files/T7_4_Urban_and_industrial.tar.bz2?download=1",
    destfile = "urban.tar.bz2", mode = "wb"
  )
}
untar("urban.tar.bz2", files = "T7.4.IM.orig_v1.0.tif")
urban <- rast("T7.4.IM.orig_v1.0.tif")

# The 30 climate classes and their colours
classes <- c(
  # Tropical
  Af = "#8276D1", Am = "#869FEC", Aw = "#AACFED",
  # Arid
  BWh = "#F8A6A0", BWk = "#F9D4C6", BSh = "#F7C67E", BSk = "#FDE7AD",
  # Temperate
  Csa = "#FFEA72", Csb = "#DBCA70", Csc = "#BFA66F",
  Cwa = "#AEE3B8", Cwb = "#75B990", Cwc = "#45947D",
  Cfa = "#D6E592", Cfb = "#97D178", Cfc = "#66AA5B",
  # Cold
  Dsa = "#E895D2", Dsb = "#CA7BAD", Dsc = "#DEB1C9", Dsd = "#A9849F",
  Dwa = "#DDD7F9", Dwb = "#BDBDE4", Dwc = "#9A93BE", Dwd = "#76608C",
  Dfa = "#77D9E8", Dfb = "#A9DFEB", Dfc = "#8EBCC3", Dfd = "#6592AB",
  # Polar
  ET = "#E4E1DA", EF = "#BABDC0"
)

# The classes with the same letter are in the same row of the key
key_rows <- rep(letters[1:9], times = c(3, 4, 3, 3, 3, 4, 4, 4, 2))

# Combine blocks of 10 by 10 cells (a block is urban if any of its cells has a
# value of 1). This step takes a minute or two.
blocks <- aggregate(urban == 1, fact = 10, fun = "max", na.rm = TRUE)

# Find the climate class at the centre of each block
centres <- xyFromCell(blocks, 1:ncell(blocks))
class <- extract(climate, centres)[, 1]

# Replace the climate with class 31 where the block is urban
class[which(values(blocks) == 1)] <- 31

# Draw the classes
map <- zmap(
  matrix(class, nrow = nrow(blocks), byrow = TRUE),
  coords = list(lat = yFromRow(blocks), lon = xFromCol(blocks)),
  projection = "robinson",
  extent = c(-180, 180, -57, 85), # West, east, south and north
  coast = FALSE,
  graticule = FALSE,
  border = FALSE,
  missing = "white"
) |>
  zlabels(label = "Köppen–Geiger climate classes and urban occurrence") |>
  zclasses(c(classes, T7.4 = "#971F24"), groups = c(key_rows, "j"))

# Add the titles
fig <- zfigure(
  map,
  font = 8,
  title = "Urban and industrial ecosystems",
  subtitle = "Red indicates at least one mapped T7.4 cell per 5 arc minutes. Other colours show climate at the cell centre.",
  caption = paste(
    "Climate 1991 to 2020, Beck et al. (2023). T7.4 major occurrence, Keith et al. (2020),",
    "doi:10.5281/zenodo.4018314, CC BY 4.0. Unmarked locations have unknown occurrence."
  )
)

# Save the figure at a high resolution to keep the small red blocks (mm)
zsave(fig, "occurrence.png", width = 187, height = 138, dpi = 720)
