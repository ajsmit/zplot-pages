# Requires zplot 2.1.0.9031 or later
# A simulated pressure low south-west of Iceland. All weather values are synthetic.
library(zplot)

lon <- seq(-38, -10, by = .1)
lat <- seq(57, 69, by = .1)
east <- (lon + 28) * cos(62 * pi / 180)
north <- lat - 62
r2 <- outer(north^2, east^2, "+")
pressure <- 1016 - 44 * exp(-r2 / 16)
levels <- seq(976, 1012, 4)
p <- zplot(pressure,
  coords = list(lat = lat, lon = lon),
  limits = c(972, 1016),
  cmap = c("#477DAB", "#9DCED7", "#D8EBD4", "#FFF0C8"),
  contours = levels, index_contours = levels[seq(1, length(levels), 2)],
  contour_colour = "#1D4868", contour_size = 9,
  contour_width_mm = 0.13229, index_width_mm = 0.29104
) |>
  zlabels(label = "Sea level pressure (hPa)") |>
  zmap(projection = "lambert", coast = FALSE, graticule = FALSE) |>
  zrelief(curved = TRUE, halo = "white", repeat_mm = 110) |>
  zearth(scale = 10, layers = "coast", download = TRUE, colours = c(coast = "#233945")) |>
  zcartography(labels = "degrees", frame = "graduated", interval = c(5, 2))

# Wind circulates anticlockwise around the low. Components are in knots.
obs <- expand.grid(lon = seq(-34, -14, 4), lat = seq(58.5, 67.5, 1.8))
# Leave space around the two town symbols on the island.
obs <- subset(obs, lat < 63 | lon < -24)
x <- (obs$lon + 28) * cos(62 * pi / 180)
y <- obs$lat - 62
strength <- 21 * exp(-(x^2 + y^2) / 22)
p <- zbarbs(p,
  u = -y * strength, v = x * strength, x = obs$lon, y = obs$lat,
  length_mm = 6, spacing_mm = 14, colour = "#102B43"
)

# Fix one label with a leader and let zplot position the second name.
places <- subset(maps::world.cities, country.etc == "Iceland" &
  name %in% c("Reykjavik", "Akureyri"))
offset <- matrix(NA_real_, nrow(places), 2)
offset[places$name == "Reykjavik", ] <- c(4, -12)
p <- zsymbol(p, places$long, places$lat, "station", size_mm = 2.6, fill = "#B23420") |>
  znames(labels = places$name, offset = offset, size = 9, leader = TRUE)
fig <- zfigure(p,
  title = "A low south-west of Iceland", font = 11,
  caption = "Simulated pressure and wind (knots). Coastline from Natural Earth. Towns from maps."
)

# Positions in the report are measured in millimetres from the lower left of the map.
report <- zsave(fig, "label-placement.png", 180, 170, dpi = 216, label_report = TRUE)
write.csv(report, "label-placement.csv", row.names = FALSE, fileEncoding = "UTF-8")
print(subset(report, status == "skipped"))
zsave(fig, "label-placement.pdf", 180, 170, dpi = 216)

narrow <- zsave(fig, "label-placement-85.png", 85, 104, dpi = 144, label_report = TRUE)
write.csv(narrow, "label-placement-85.csv", row.names = FALSE, fileEncoding = "UTF-8")
