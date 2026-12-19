# Run beside peninsula.zip. The Cyclades example uses Natural Earth at 1:10 million.
library(zplot)
library(sf)

# Use a generous source window and project each line before clipping the map.
islands <- zearth_data(10, layers = "coast", download = TRUE)$geometry$coast
# The source stores WGS 84 longitude and latitude without a CRS attribute.
islands <- st_crop(islands, xmin = 24.5, ymin = 36.4, xmax = 26, ymax = 37.7)
islands <- st_transform(st_set_crs(islands, 4326), 32635)
bounds <- c(314000, 382000, 4079000, 4121000)
sea <- zwater(islands, bounds, c(348834, 4101770))
# Check that three known inland points remain dry.
landmarks <- st_as_sf(data.frame(
  island = c("Paros", "Naxos", "Antiparos"), x = c(336362, 365730, 327355),
  y = c(4100893, 4101485, 4095522)), coords = c("x", "y"), crs = 32635)
stopifnot(!any(lengths(st_intersects(landmarks, sea))))
ink <- "#132E3E"
isles <- zbasemap(bounds = bounds, crs = 32635, background = "#F8EACF") |>
  zshore(islands, sea, distances = c(4400, 3300, 2400, 1650, 1050, 600, 300, 120),
         fill = "#135069", tint = "#C1F2E832") |>
  zlayer(islands, colour = "#092D40", width_mm = .21) |>
  zmark(c(336300, 365650), c(4100300, 4101900), "text",
        text = c("P A R O S", "N A X O S"), size = 12, face = 2, colour = ink) |>
  zmark(326900, 4096700, "text", text = "Antiparos", angle = 62, size = 10,
        colour = ink, halo = "#F8EACF") |>
  zmark(330000, 4115000, "text", text = "A e g e a n    S e a",
        size = 16, face = 3, colour = "#E4F4F0")
island_sheet <- zsheet(isles, "Paros and Naxos", subtitle = "G R E E C E    /    C Y C L A D E S",
  scale = 250000, ticks = 10000,
  caption = "WGS 84   /   UTM 35N (km)       •       Coastal tints indicate distance from shore       •       Generalised coastline from Natural Earth, 1:10 million")
zsave(island_sheet, "cyclades.pdf", 296, 249, dpi = 450)
zsave(island_sheet, "cyclades.png", 296, 249, dpi = 185)

# Extract the outer shoreline of each reservoir and reconstruct its water area.
folder <- tempfile()
stopifnot(digest::digest(file = "peninsula.zip", algo = "sha256") ==
  "b87060e12db2ab07a6b552a6a47ed90b8080b1ba79eb94f07397f80597e7ffc4")
unzip("peninsula.zip", exdir = folder)
land <- zmap_data(file.path(folder, "layers.gpkg"), "land")
lakes <- land[land$name %in% c("Woodhead Reservoir", "Hely-Hutchinson Reservoir"), ]
stopifnot(nrow(lakes) == 2)
box <- c(259650, 261350, 6236850, 6237900)
r <- zmap_data(file.path(folder, "height.tif"), units = "m")
r <- terra::crop(r, terra::ext(box))
view <- zplot(r, aspect = "equal", interpolate = "bilinear", contours = seq(600, 1100, 20),
             index_contours = seq(600, 1100, 100), contour_colour = "#58452C82",
             contour_width_mm = .09525, index_width_mm = .15875, contour_size = 8,
             contour_labels = function(x) paste(x, "m")) |>
  zsmooth(width = .95) |>
  zrelief(shade = TRUE, curved = TRUE, repeat_mm = 95)
for (i in seq_len(nrow(lakes))) {
  polygon <- st_geometry(lakes[i, ])
  bank <- st_boundary(polygon)
  inside <- st_coordinates(st_point_on_surface(polygon))[1, 1:2]
  wet <- zwater(bank, box, inside)
  stopifnot(abs(as.numeric(st_area(wet)) - as.numeric(st_area(polygon))) < .01)
  view <- zshore(view, bank, wet, distances = c(80, 50, 30, 15, 6),
                 fill = "#185A70", tint = "#D2F0EB35") |>
    zlayer(bank, width_mm = .22, colour = "#0C4456")
}
view <- view |>
  zmark(260236, 6237330, "text", text = "Woodhead", size = 12, angle = 8, face = 3,
        colour = "white", halo = "#174C61") |>
  zmark(260695, 6237420, "text", text = "Hely-Hutchinson", size = 11, angle = 54, face = 3,
        colour = "white", halo = "#174C61")
reservoirs <- zsheet(view, "The reservoirs of Table Mountain",
  subtitle = "S O U T H   A F R I C A    /    C A P E   T O W N", scale = 6250, ticks = 250,
  caption = "WGS 84   /   UTM 34S (km)       •       Contours 20 m       •       Shore distance tints    •    Water margins © OpenStreetMap contributors, ODbL       •       Relief USGS via Mapzen")
zsave(reservoirs, "reservoirs.pdf", 296, 249, dpi = 450)
zsave(reservoirs, "reservoirs.png", 296, 249, dpi = 185)
