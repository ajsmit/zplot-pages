# Requires zplot 2.1.0.9033 or later
# Groundwater on two sides of a fault
# Can we interpolate water levels across a fault? We simulate a survey in which
# the water level changes abruptly at the fault. One map ignores the fault, and
# the other treats each side separately.

# Load the package
library(zplot)

# ---- Simulate the survey ----

# The grid of the maps (m)
x <- seq(1, 399, by = 2)
y <- seq(1, 239, by = 2)

# The easting of the fault at each northing
fault <- function(y) 173 + 0.23 * y

# The side of the fault: 1 is west and 2 is east
side_of <- function(x, y) ifelse(x > fault(y), 2, 1)

# The water level (hydraulic head), which is 24 m higher on the eastern side
water_level <- function(x, y) {
  86 + 0.044 * x + 8 * sin(y / 60) + 24 * (side_of(x, y) - 1)
}

# Place the wells near the points of a regular grid
set.seed(503)
wells <- expand.grid(x = seq(20, 380, by = 40), y = seq(20, 220, by = 40))
wells$x <- wells$x + runif(nrow(wells), -10, 10)
wells$y <- wells$y + runif(nrow(wells), -10, 10)

# Measure the water level and note the side of the fault
wells$level <- water_level(wells$x, wells$y)
wells$side <- side_of(wells$x, wells$y)

# The side of the fault for every cell of the map
cell_side <- outer(y, x, function(y, x) side_of(x, y))

# ---- Draw the two maps ----

# A function that interpolates the water level from wells with the same number
draw_map <- function(well_side, map_side, title) {
  zgrid(
    wells$x, wells$y, wells$level,
    x, y,
    method = "idw", # Nearby wells have more weight
    radius = 95, # Use wells within 95 m
    region = well_side,
    target = map_side,
    cmap = rev(hcl.colors(256, "YlGnBu")),
    limits = c(80, 140),
    aspect = "equal"
  ) |>
    zdeclare(units = "m") |>
    zlabels(
      label = "Hydraulic head (m)",
      xlab = "Easting (m)",
      ylab = "Northing (m)",
      title = title
    ) |>
    # The wells
    zmark(wells$x, wells$y, fill = "white", size_mm = 1.3, width_mm = 0.15) |>
    # The fault
    zline(fault(y), y, "boundary", width_mm = 0.45, colour = "#90284C") |>
    # The line of the section, from A to B
    zmark(c(0, 400), c(120, 120), "line", width_mm = 0.32, colour = "#132D40") |>
    zmark(
      c(12, 388), c(127, 127), "text",
      text = c("A", "B"), size = 7.5, face = 2, halo = "white"
    )
}

# Ignore the fault by giving all the wells and cells the same number
a <- draw_map(
  rep(1, nrow(wells)), matrix(1, length(y), length(x)),
  title = "a    All nearby wells"
)

# Interpolate each side separately
b <- draw_map(
  wells$side, cell_side,
  title = "b    Wells in the same fault block"
)

maps <- zfigure(
  a, b,
  ncol = 2,
  share = TRUE,
  font = 9,
  title = "Groundwater across a fault",
  subtitle = "Simulated well observations    /    Inverse distance weighting within 95 m"
)

# ---- Draw the section from A to B ----

# The elevation of the ground (m)
ground <- function(x) 149 + 0.025 * x + 7 * cos(x / 53)

# Draw the ground, and fill the area below with a light colour
section <- zplot(
  x, ground(x),
  colour = "#493D31"
) |>
  zlabels(
    xlab = "Distance from A (m)",
    ylab = "Elevation (m)",
    title = "c    Section A to B"
  ) |>
  zaxes(x = c(0, 400), y = c(30, 190), fixed = TRUE) |>
  zmark(
    c(x, rev(x)), c(ground(x), rep(30, length(x))), "polygon",
    colour = NA, fill = "#D9CBA866" # The last two digits make the fill transparent
  ) |>
  zmark(type = "line", colour = "#493D31", width_mm = 0.48) |>
  # The fault
  zline(
    rep(fault(120), 2), c(30, ground(fault(120))), "boundary",
    colour = "#90284C"
  )

# Three types of rock
rocks <- c(Sand = "#EDB658", Clay = "#994969", Gravel = "#357C79")

# Four boreholes: the position, the direction (degrees), and the depth at which
# the gravel was first found (there is missing core in the second borehole)
boreholes <- data.frame(
  x = c(55, 142, 267, 348),
  azimuth = c(90, 270, 90, 270),
  gravel_from = c(62, 74, 62, 62)
)

# Add one borehole at a time
for (i in 1:4) {
  hole <- boreholes[i, ]
  path <- zborehole(
    collar = c(hole$x, 120, ground(hole$x)), # The top of the hole
    depth = seq(0, 100, by = 10),
    azimuth = hole$azimuth,
    inclination = seq(4, 24, by = 2), # The angle from the vertical increases
    section = cbind(c(0, 400), 120),
    corridor = 2
  )
  # The rocks between two depths along the hole
  log <- zsection(
    path,
    from = c(0, 28, hole$gravel_from),
    to = c(28, 62, 100),
    value = names(rocks),
    colours = rocks
  )
  # Copy the borehole to the section
  section$marks <- c(section$marks, log$marks)
}

# Add the water level on each side of the fault (row 60 of the map is at 119 m)
for (side in 1:2) {
  cells <- which(side_of(x, 120) == side)
  section <- zmark(
    section, x[cells], b$z[60, cells], "line",
    colour = "#13639B", width_mm = 0.6
  )
}

# Add a key at the top of the section
section <- section |>
  zmark(
    x = c(16, 94, 160), xend = c(26, 104, 170), y = rep(179, 3),
    type = "segments", colour = rocks, width_mm = 2.3
  ) |>
  zmark(
    c(31, 109, 175), rep(179, 3), "text",
    text = names(rocks), size = 8, just = "left"
  ) |>
  zmark(c(245, 267), c(179, 179), "line", colour = "#13639B", width_mm = 0.6) |>
  zmark(273, 179, "text", text = "Hydraulic head", size = 8, just = "left")

section <- zfigure(
  section,
  font = 9,
  caption = paste(
    "Dashed lines mark the fault. The section uses the nearest grid row in b.",
    "Four deviated boreholes show logged intervals. The gap marks missing core. All elevations use a local datum."
  )
)

# ---- Combine the maps and the section ----

fig <- zlayout(maps, section, ncol = 1, heights = c(1.1, 1))

# Save the figure (width and height in mm)
zsave(fig, "geology.png", width = 180, height = 181, dpi = 190)
