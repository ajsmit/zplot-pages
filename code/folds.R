# zplot version 2.1.0.9038
# Simulated geology. The fold axes and river are illustrative.
library(zplot)
library(sf)
east <- 440000
north <- 6150000
width <- 6000
height <- 4400
y <- seq(0, height, 5)
bend <- 225 * sin(y/660) - 83 * cos(y/355)
contact <- function(x) {
  if (x %in% c(0, width)) return(cbind(east + x, north + y))
  trace <- x + bend + 50*sin(y/270 + x/350) + 4*sin(y/11 + x/80)
  cbind(east + trace, north + y)
}
edges <- lapply(c(0, 410, 935, 1210, 1890, 2220, 2940, 3840, 4380,
                  4860, 5360, width), contact)
strip <- function(i) {
  a <- edges[[i]]
  b <- edges[[i + 1]]
  st_polygon(list(rbind(a, b[nrow(b):1, ], a[1, ])))
}
# Oldest to youngest. The same contact separates neighbouring units.
rocks <- c("Sandstone", "Shale", "Limestone", "Siltstone", "Mudstone", "Gravel")
beds <- st_sf(unit = rocks[c(4,3,2,1,2,3,4,5,6,5,4)],
              geometry = st_sfc(lapply(1:11, strip), crs = 32734))
denominator <- 25000
units <- zgeneralise(beds, scale = denominator, tolerance_mm = .24)
print(c(source = nrow(st_coordinates(beds)), drawn = nrow(st_coordinates(units))))
stopifnot(identical(beds$unit, units$unit),
          all(st_is_valid(units)),
          abs(as.numeric(sum(st_area(units))) - width*height) < 1e-4)

map <- zbasemap(bounds = c(east, east + width, north, north + height), crs = 32734)
colours <- c("#EFB784", "#B6C9A4", "#9DC9D4", "#F2DEAC", "#CDBCD3", "#EFECE0")
for (i in seq_along(rocks)) {
  map <- zlayer(map, units[units$unit == rocks[i], ], label = rocks[i],
                fill = colours[i], colour = "#594B42", width_mm = .24)
}

map <- map |>
  zline(east + 1550 + bend, north + y, "anticline", key = "Anticline",
        colour = "#843650", spacing_mm = 34, width_mm = .6) |>
  zline(east + 4620 + bend, north + y, "syncline", key = "Inferred syncline",
        colour = "#643657", location = "inferred", spacing_mm = 34, width_mm = .6) |>
  zline(east + 3380 + 245*sin(y/640) + 90*cos(y/191), north + y,
        "stream", colour = "#12618A", label = "Willow River", repeat_mm = 76,
        width_mm = 1.1, label_size = 11, halo = "#FEF8EA")

# Select survey sites for this scale. Retain the reference station.
sites <- st_as_sf(data.frame(
  id = c("A", "B", "C", "D", "E", "F"),
  limit = c(25000, 10000, 50000, 5000, 10000, 50000),
  x = east + c(690, 3920, 2460, 760, 3870, 5400),
  y = north + c(3400, 1570, 2310, 3020, 1890, 890)
), coords = c("x","y"), crs = 32734)
selected <- zfeatures(sites, denominator, max_scale = "limit", protect = "B")
print(attr(selected, "selection"))
map <- zlayer(map, selected, site = "id", size_mm = 2.2,
              colour = "white", fill = "#392F37")
sheet <- zsheet(map, "Fold axes in the Willow valley",
  subtitle = "07     /     SIMULATED GEOLOGY     •     UNITS FROM OLDEST TO YOUNGEST",
  scale = denominator, ticks = 1000, key = "auto", accent = "#823851",
  caption = "Illustrative map   •   A, B, C and F mark survey sites   •   WGS 84 / UTM 34S   •   All locations and measurements are fictitious")
proof <- zsave(sheet, "folds.pdf", 297, 297, layout_report = TRUE)
print(proof$labels)
stopifnot(sum(proof$labels$type == "path" & proof$labels$status == "placed") >= 2,
          setequal(selected$id, c("A","B","C","F")))
zsave(sheet, "folds.png", 297, 297, dpi = 160)
