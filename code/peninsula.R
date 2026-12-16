# zplot version 2.1.0.9002
# Cape Town and Table Mountain. Use the A3 PDF at actual size.
# Global terrain data courtesy of USGS via Mapzen Terrain Tiles.
# Vector data © OpenStreetMap contributors, ODbL, via BBBike.
# https://www.openstreetmap.org/copyright
library(zplot)
library(sf)

# Use the local copy when available. Verify the source archive before extraction.
bundle <- "peninsula.zip"
if (!file.exists(bundle)) bundle <- file.path(Sys.getenv("ROOT"), "data", "peninsula.zip")
if (!file.exists(bundle)) {
  bundle <- tempfile(fileext = ".zip")
  download.file("https://ajsmit.github.io/zplot-pages/data/peninsula.zip", bundle, mode = "wb")
}
stopifnot(digest::digest(file = bundle, algo = "sha256") ==
  "b87060e12db2ab07a6b552a6a47ed90b8080b1ba79eb94f07397f80597e7ffc4")
folder <- tempfile()
unzip(bundle, exdir = folder)
read_map <- function(layer) st_read(file.path(folder, "layers.gpkg"), layer = layer, quiet = TRUE)
sea <- read_map("ocean")
coast <- read_map("coast")
land <- read_map("land")
roads <- read_map("network")
sites <- read_map("sites")
r <- terra::rast(file.path(folder, "height.tif"))
terra::units(r) <- "m"
stopifnot(terra::same.crs(r, "EPSG:32734"), st_crs(roads) == st_crs(32734),
          all(dim(r)[1:2] == c(1017, 819)))

levels <- seq(20, 1060, 20)
index <- seq(100, 1000, 100)
ink <- "#182F34"
blue <- "#346775"

# A single elevation grid supplies the light and the labelled isolines.
relief <- zgis(r, aspect = "equal",
  contours = levels, index_contours = index, contour_size = 6.25,
  contour_colour = ifelse(levels %in% index, "#252425BF", "#33333373"),
  contour_width = .205, index_width = .43,
  contour_labels = function(v) ifelse(v %in% index,
    paste(format(v, big.mark = ",", trim = TRUE), "m"), "")
) |>
  zsmooth(width = 1.05) |>
  zrelief(shade = TRUE, curved = TRUE, repeat_mm = 120, halo = "white",
          label_colour = "#21201E", label_face = "bold")

# Coastal tints follow distance from the shoreline, independent of depth.
p <- zlayer(relief, sea, fill = "#DAE9EA", colour = NA)
shore <- st_union(st_geometry(coast))
for (radius in c(780, 520, 330, 195, 105, 50)) {
  zone <- st_intersection(st_geometry(sea), st_buffer(shore, radius, nQuadSegs = 6))
  p <- zlayer(p, st_simplify(zone, dTolerance = 2), fill = "#FFFFFF2D", colour = NA)
}
p <- p |>
  zlayer(subset(land, kind %in% c("wood", "forest", "garden")), fill = "#73997757", colour = NA) |>
  zlayer(subset(land, kind %in% c("park", "golf_course", "pitch", "recreation_ground")),
    fill = "#99BA825E", colour = NA) |>
  zlayer(subset(land, kind %in% c("orchard", "vineyard")), fill = "#B0B97169", colour = NA) |>
  zlayer(subset(land, kind == "beach"), fill = "#EAD9B5", colour = NA) |>
  zlayer(subset(land, kind %in% c("water", "reservoir", "wetland")),
    fill = "#AACED5", colour = "#649AA9", width_mm = .075) |>
  zlayer(subset(roads, kind == "stream"), colour = "#5699A9B5", width_mm = .095) |>
  zlayer(coast, colour = "#46656B", width_mm = .17) |>
  zlayer(read_map("large"), colour = NA, fill = "#8D797054")

# Draw tracks and roads in order of height above ground.
base_map <- p
p <- base_map |>
  znetwork(read_map("trails"), "kind", width_mm = .7, path = "#894929AB") |>
  znetwork(subset(roads, kind != "stream"), "kind", "zlevel", width_mm = .65,
    colour = "#726A62", major = "#F4C37C", rail = "#273238")

# Use the source coordinates for the point symbols.
stations <- subset(sites, kind == "station" & name != 'The "Blue Train"')
xy <- st_coordinates(stations)
p <- zsymbol(p, xy[,1], xy[,2], "rail_stop", size = 1.95, colour = ink)
peaks <- subset(sites, kind == "peak" & name %in% c("Lion's Head", "Devil's Peak",
  "Table Mountain (Maclear's beacon)", "Signal Hill", "The Sentinel",
  "Karbonkelberg", "Grootkop", "Constantiaberg", "Chapman's Peak", "Noordhoek Peak"))
xy <- st_coordinates(peaks)
p <- zsymbol(p, xy[,1], xy[,2], "summit", size = 2.9, colour = ink)
xy <- st_coordinates(subset(roads, kind == "cable"))
p <- zsymbol(p, xy[c(1,nrow(xy)),1], xy[c(1,nrow(xy)),2], "cableway", size = 3.4)
xy <- st_coordinates(subset(sites, name %in% c("Kloof Nek", "Constantianek")))
p <- zsymbol(p, xy[,1], xy[,2], "pass", size = 2.9)

transport <- p

# Place names by hand on the printed sheet. Distances are in mm from the south-west corner.
name_at <- function(p, label, x, y, size = 8.6, face = 1, angle = 0,
                    colour = ink, halo = "#FFFFFFEF") {
  zmark(p, 249300 + x*75, 6224625 + y*75, "text", text = label, size = size,
        face = face, angle = angle, colour = colour, halo = halo)
}
p <- p |>
  name_at("C A P E   T O W N", 157, 246, 12.4, 2) |>
  name_at("T A B L E   M O U N T A I N", 145, 179, 10.4, 2, 9) |>
  name_at("T a b l e    B a y", 174, 309, 18, 3, 0, blue, NULL) |>
  name_at("A T L A N T I C     O C E A N", 46, 179, 17, 3, 64, blue, NULL) |>
  name_at("H o u t   B a y", 83, 40, 10, 3, 0, blue, NULL) |>
  name_at("Twelve  Apostles", 109, 165, 10.5, 3, 57) |>
  name_at("Newlands Forest", 191, 179, 8.5, 3, 28, "#274A37") |>
  name_at("Kirstenbosch", 180, 155, 9, 3, 0, "#274A37") |>
  name_at(c("Sea Point", "Bantry Bay", "Clifton", "Camps Bay", "Bakoven",
            "Llandudno", "Sandy Bay", "Hout Bay", "Mouille Point", "Three Anchor Bay"),
          c(111, 98, 102, 103, 104, 59, 53, 83, 145, 114),
          c(257, 241, 230, 209, 194, 124, 105, 81, 289, 273), 9.3, 2) |>
  name_at(c("Woodstock", "Observatory", "Rondebosch", "Newlands", "Claremont",
            "Wynberg", "Constantia", "Tokai", "Green Point", "Plumstead", "Bergvliet"),
          c(196, 215, 243, 211, 211, 217, 163, 194, 143, 239, 207),
          c(242, 230, 188, 173, 161, 132, 97, 47, 276, 109, 71), 9, 2) |>
  name_at(c("Salt River", "Mowbray", "Rosebank", "Vredehoek", "Gardens", "Bo-Kaap",
            "District Six", "Oranjezicht", "Waterfront", "Paarden Eiland", "Maitland",
            "Milnerton", "Kenilworth", "Bishopscourt", "Meadowridge", "Retreat",
            "Heathfield", "Steenberg", "Westlake", "Kirstenhof", "Lakeside", "Pinelands",
            "Ottery", "Diep River", "Imizamo Yethu"),
          c(217, 240, 239, 173, 149, 159, 183, 155, 170, 224, 253, 256, 218, 201, 202,
            239, 236, 237, 195, 207, 211, 252, 253, 216, 84),
          c(238, 216, 208, 223, 234, 256, 234, 218, 281, 267, 257, 324, 146, 152, 87,
            56, 66, 28, 20, 33, 8, 229, 119, 81, 93), 8) |>
  name_at(c("Lion’s Head", "Signal Hill", "Maclear’s Beacon", "Devil’s Peak",
            "The Sentinel", "Karbonkelberg", "Grootkop", "Constantiaberg",
            "Chapman’s Peak", "Noordhoek Peak", "Constantia Nek"),
          c(127, 141, 174, 190, 57, 49, 111, 128, 81, 121, 147),
          c(227, 263, 190, 208, 42, 70, 142, 51, 6, 23, 114), 8.4, 4)
p <- p |>
  zsymbol(249300 + 75*c(187, 78, 178), 6224625 + 75*c(271, 59, 159),
          c("harbour", "harbour", "park"), size = 3.8, colour = "#24464A") |>
  name_at("Port of Cape Town", 202, 285, 8.5, 3, 0, blue, NULL) |>
  name_at("Groot Constantia", 164, 86, 8, 3, 11, "#38563A") |>
  name_at("Silvermine", 146, 24, 9, 3, 29, "#38563A")

# OpenStreetMap landmarks. Large sites use a point within or near the site.
p <- p |>
  zsymbol(c(259580, 267623), c(6245730, 6248155), "lighthouse", size = 3.7) |>
  zsymbol(c(265479, 267876, 261099), c(6241459, 6240047, 6245364),
          "hospital", size = 3, colour = "#913F30") |>
  zsymbol(c(261048, 261684), c(6242719, 6231382), "museum", size = 3.3) |>
  zsymbol(265177, 6240218, "viewpoint", size = 3.4) |>
  name_at("Rhodes Memorial", 207, 212, 7.3, 3) |>
  name_at("University of Cape Town", 213, 199, 7.4, 3, 0) |>
  name_at("Groote Schuur", 209, 220, 7.1, 3) |>
  name_at("Astronomical Observatory", 240, 235, 7.1, 3)
# A larger scale reveals individual buildings around the Company's Garden.
detail <- zbasemap(bounds = c(260950, 261800, 6242600, 6243250),
                    crs = 32734, background = "#F4F0E8") |>
  zlayer(subset(land, name == "Company's Garden"), fill = "#CEE0B8", colour = NA) |>
  zlayer(read_map("blocks"), fill = "#C7BFB1", colour = "#948B7D", width_mm = .064) |>
  zlayer(read_map("streets"), colour = "#FFFFFF", width_mm = 1.14) |>
  znetwork(read_map("streets"), "kind", "zlevel", width_mm = 2.05,
    colour = "#A5947A", fill = "#FFF7EB", major = "#F7CD88", label_size = 6.3,
    labels = c("Long Street" = .5, "Queen Victoria Street" = .43,
      "Government Avenue" = .46, "Roeland Street" = .6, "Plein Street" = .46,
      "Parliament Street" = .58, "Barrack Street" = .52, "Loop Street" = .43,
      "Saint Johns Road" = .45))
detail <- zsymbol(detail, 261048, 6242719, "museum", size = 4)

# Compose the printed sheet.
art <- zsheet(p, "Cape Town & Table Mountain",
    scale = 75000, ticks = 5000, subtitle = "S O U T H   A F R I C A     /     W E S T E R N   C A P E",
    key = c(road = "Main road", rail = "Railway", rail_stop = "Station",
            path = "Trail", summit = "Summit", cableway = "Cableway", pass = "Pass", hospital = "Hospital", museum = "Museum"),
    inset = detail, box = c(9, 255, 85, 65), inset_title = "City Bowl    /    Company’s Garden",
    caption = "WGS 84   /   UTM 34S (km)        •        Contours 20 m   /   Index 100 m        •        Relief   USGS via Mapzen        •        © OpenStreetMap contributors   /   ODbL        •        December 2026")

# Export both the print and screen editions.
stopifnot(identical(zdescribe(art)$body, "map"))
zsave(art, "peninsula.pdf", 297, 420, dpi = 600)
zsave(art, "peninsula.png", 297, 420, dpi = 185)
