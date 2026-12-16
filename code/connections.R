# zplot version 2.1.0.9002
# Acoustic telemetry schematic. Each coordinate unit spans one millimetre
# on the 180 by 108 mm page. The positions illustrate a survey design.
library(zplot)
library(grid)

ink <- "#193848"
teal <- "#08786F"
lead <- "#335E91"
orange <- "#CA551F"
water <- "#E7F5F6"
mm <- function(x) unit(x, "mm")
pen <- function(colour, width, fill = NA, end = "round") {
  gpar(
    col = colour, fill = fill, lwd = width * 96 / 25.4,
    lineend = end, linejoin = "round"
  )
}
path <- function(x, y, colour = ink, width = .32, end = "round") {
  grid.lines(mm(x), mm(y), gp = pen(colour, width, end = end))
}
area <- function(x, y, fill, colour = NA, width = .25) {
  grid.polygon(mm(x), mm(y), gp = pen(colour, width, fill))
}
label <- function(text, x, y, size = 9, colour = ink, just = "centre", family = "sans") {
  grid.text(text, mm(x), mm(y),
    just = just,
    gp = gpar(col = colour, fontsize = size, fontfamily = family)
  )
}

# Radius is measured to the centre of the outline. The shape and the
# connector use the same dimensions, including for transparent symbols.
node <- function(x, y, r, shape = "circle", colour = ink, fill = NA, width = .36) {
  list(x = x, y = y, r = r, shape = shape, colour = colour, fill = fill, width = width)
}
paint <- function(a) {
  gp <- pen(a$colour, a$width, a$fill)
  if (a$shape == "circle") grid.circle(mm(a$x), mm(a$y), mm(a$r), gp = gp)
  if (a$shape == "square") grid.rect(mm(a$x), mm(a$y), mm(2 * a$r), mm(2 * a$r), gp = gp)
  if (a$shape == "diamond") {
    grid.polygon(mm(a$x + a$r * c(-1, 0, 1, 0)), mm(a$y + a$r * c(0, 1, 0, -1)), gp = gp)
  }
}
strokes <- zstrokes(head = "curved")
scene <- zplot(matrix(1, 108, 180),
  coords = list(y = (1:108) - .5, x = (1:180) - .5),
  cmap = c("white", "white"), limits = c(0, 1),
  aspect = "equal", strokes = strokes, family = "sans"
)
t <- seq(.017, .983, length.out = 201)
scene <- scene |>
  zmark(99 + 56 * t, 84 + 7 * t + 32 * t * (1 - t), "line", colour = teal, arrow_at = .5) |>
  zmark(c(12, 26), c(54, 60), "segments", c(26, 40), c(60, 53),
    colour = teal, arrow_at = .58, shorten_mm = 1.45
  ) |>
  zmark(59, 47.6, "segments", 99, 48,
    colour = orange,
    decoration = "wave", pitch_mm = 4.5, shorten_mm = c(1.33, 2.2)
  ) |>
  zmark(99, 71.5, "segments", 99, 48,
    colour = lead, width_mm = .26,
    decoration = "coil", pitch_mm = 2.45, amplitude_mm = 1.5,
    shorten_mm = c(.68, 2.2)
  ) |>
  zmark(10, 16, "segments", 56, 16,
    head = "open", colour = teal,
    arrow_at = .58, shorten_mm = c(2.2, 2.75)
  ) |>
  zmark(67, 16, "segments", 113, 16,
    colour = teal,
    arrow_at = .58, shorten_mm = c(2.2, 2.75)
  ) |>
  zmark(124, 16, "arrows", 170, 16,
    head = "stealth", colour = teal,
    shorten_mm = c(2.2, 3.75)
  )

# The grid drawing adds the shore, instruments and symbols.
bottom <- splinefun(c(7, 22, 44, 68, 90, 110, 125, 132, 139, 145, 158, 173),
  c(33, 32, 35, 33, 32, 35, 38, 52, 69, 77, 81, 79),
  method = "monoH.FC"
)
background <- function(p) {
  edge <- strokes$axis
  grid.rect(gp = gpar(col = NA, fill = "white"))
  label("Acoustic telemetry", 7, 97, 18, just = "left", family = "serif")

  # Shelf and shore, with one continuous waterline.
  x <- seq(7, 173, by = .1)
  surface <- 74 + .34 * sin(x * .82) + .12 * sin(x * 1.6)
  area(c(x, 173, 7), c(surface, 27, 27), water)
  area(c(x, 173, 7), c(bottom(x), 27, 27), "#EFEADF")
  path(x, bottom(x), "#897F6B", edge)
  sea <- x[bottom(x) <= surface]
  path(sea, surface[seq_along(sea)], "#5D9DAA", edge)
  path(c(7, 173), c(27, 27), "#B3ACA1", edge / 2)
}

instruments <- function(p) {
  w <- strokes$line
  edge <- strokes$axis
  transmitter <- node(99, 84, 1.12, colour = teal, fill = "white")
  station <- node(155, 91, 1.12, colour = teal, fill = "white")
  label("Radio link", 127, 100, colour = teal)
  path(c(151.5, 155, 158.5), c(bottom(151.5), 90, bottom(158.5)), ink, w)
  path(c(153.6, 157.1, 152.9, 156.4), c(86, 84, 84, 86), ink, edge)
  path(c(155, 155), c(89, 91), ink, w)
  paint(station)
  label("Shore station", 154.5, 73.5)
  label("Relay buoy", 88, 82, just = "right")

  # A flexible lead and a separate mooring.
  socket <- node(99, 71.5, .68, colour = lead, fill = "white", width = edge)
  hydrophone <- node(99, 48, 2.2, colour = ink, fill = "white", width = w)
  label("Coiled lead", 93.5, 60, colour = lead, just = "right")
  label("Hydrophone", 99, 41.5)
  path(c(103, 120), c(73, bottom(120)), "#556B70", edge)
  area(c(117.8, 119, 121, 122.2), c(bottom(117.8), 39, 39, bottom(122.2)), ink)
  label("Mooring", 119, 56, colour = "#445C62")
  path(c(99, 99), c(75, 84), ink, w)
  area(c(93, 105, 103, 95), c(75, 75, 71.5, 71.5), "#F2A357", ink, w)
  area(c(97, 97, 101, 101), c(75, 78.8, 78.8, 75), "white", ink, w)
  paint(transmitter)
  paint(socket)

  # Successive positions, a tagged fish and its transmission.
  fixes <- list(
    node(12, 54, 1.45, colour = teal), node(26, 60, 1.45, colour = teal),
    node(40, 53, 1.45, colour = teal)
  )
  for (a in fixes) paint(a)
  label("Previous positions", 26, 66, colour = teal)
  area(c(52, 54, 59, 60), c(53, 56.7, 54, 52), ink)
  area(c(52, 55, 58), c(50, 46.2, 49), ink)
  area(c(45, 46.5, 45, 50), c(54.5, 51, 47.5, 51), ink)
  xfish <- seq(48.5, 67, length.out = 100)
  profile <- splinefun(c(48.5, 50, 54, 59, 63, 67), c(.58, .82, 2.65, 3.33, 2.52, 0),
    method = "monoH.FC"
  )(xfish)
  area(c(xfish, rev(xfish)), c(51 + profile, 51 - rev(profile)), ink)
  grid.circle(mm(63.6), mm(51.85), mm(.48), gp = gpar(fill = "white", col = NA))
  tag <- node(59, 47.6, 1.33, colour = ink, fill = "#F1A14E", width = .28)
  paint(tag)
  label("Acoustic tag", 59, 41.1)
  path(c(59, 59), c(43.8, 46.27), "#667D83", .17)
  label("Acoustic signal", 81, 53, colour = orange)
  paint(hydrophone)
  grid.circle(mm(99), mm(48), mm(.86), gp = gpar(fill = orange, col = NA))

  # The same line weight, three different ways to show direction.
  for (i in 1:3) {
    left <- c(10, 67, 124)[i]
    a <- node(left, 16, 2.2, colour = ink, width = w)
    b <- node(left + 46, 16, 2.75, c("diamond", "circle", "square")[i], ink, width = w)
    paint(a)
    paint(b)
    label(c("Straight barb", "Curved barb", "Filled tip with clearance")[i], left + 23, 7.5, 8.5)
  }
}
figure <- zcompose(scene, function(p, dpi) {
  zdraw(p, dpi, bare = TRUE, underlay = background, overlay = instruments)
})
zsave(figure, "connections.pdf", width = 180, height = 108)
zsave(figure, "connections.png", width = 180, height = 108, dpi = 200)
