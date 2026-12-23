# zplot version 2.1.0.9036
# Simulated outcrop measurements and boreholes in a local survey grid.
library(zplot)
line <- rbind(c(0, 90), c(400, 90))
east <- c(65, 195, 340)
north <- c(87, 96, 90)
terrain <- function(y, x) 68 + 13 * sin((x - 65) / 105) + (y - 90) / 7
top <- terrain(north, east)
ids <- c("B1", "B2", "B3")
holes <- lapply(seq_along(ids), function(i) {
  zborehole(c(east[i], north[i], top[i]), 0:140, c(90, 270, 90)[i], c(8, 14, 6)[i],
    section = line, corridor = 10
  )
})
names(holes) <- ids

x <- 0:400
y <- 0:180
height <- outer(y, x, terrain)
base_map <- zplot(height,
  coords = list(y = y, x = x), aspect = "equal",
  cmap = colorRampPalette(c("#C5DDD4", "#F6F4DD", "#E6CFA4"))(100),
  contours = seq(50, 95, 5), contour_colour = "#91795780", contour_width_mm = 0.04233
) |>
  zlabels(
    title = "Outcrops and boreholes   /   Simulated survey",
    xlab = "East (m)",
    ylab = "North (m)",
    label = "Elevation (m)"
  ) |>
  zdeclare(local = list(origin = "Survey peg", bearing = 0, units = "m"))
map <- base_map |>
  zmark(0, 90, "segments", 400, 90, linetype = 2, colour = "#294C59") |>
  zmark(east, north, "points", size_mm = 2, fill = "#193F4A") |>
  zmark(east, north, "text", text = ids, offset_mm = c(0, 4), size = 9, face = 2) |>
  zsymbol(c(42, 125, 187, 274, 355), c(125, 47, 140, 49, 128), "bedding",
    strike = c(0, 22, 8, 350, 320), dip = c(0, 32, 49, 66, 90), size_mm = 7, key = TRUE
  ) |>
  zsymbol(c(70, 248, 325), c(37, 129, 47), "foliation",
    dip_direction = c(230, 245, 263), dip = c(55, 62, 71), size_mm = 7, colour = "#872F32", key = TRUE
  )

planes <- data.frame(
  hole = rep(ids, each = 2), depth = c(22, 101, 31, 87, 39, 104),
  strike = c(14, 31, 9, 204, 312, 325), dip = c(25, 38, 54, 67, 72, 59)
)
section <- zsection(holes,
  hole = rep(ids, each = 3),
  from = c(0, 32, 85, 0, 50, 91, 0, 58, 121),
  to = c(32, 78, 140, 50, 91, 140, 58, 112, 140),
  value = c(
    "Sandstone", "Shale", "Quartzite", "Sandstone", "Shale",
    "Quartzite", "Shale", "Sandstone", "Quartzite"
  ),
  colours = c(Sandstone = "#CC893E", Shale = "#428487", Quartzite = "#635689"),
  structures = planes, trace_m = 37, title = "West to east   /   Vertical section"
) |> zaxes(x = c(0, 400))
fig <- zfigure(map, section, ncol = 1)
zsave(fig, "field-section.pdf", 210, 265)
zsave(fig, "field-section.png", 210, 265, dpi = 175)
