# zplot version 2.1.0.9037
# Surfaces and volumes in three dimensions
# Six ways to draw data that have a height or a depth. The elevations are the
# volcano dataset that comes with R, and the mineral grades are simulated.

# Load the package
library(zplot)
library(zplot3d)

# ---- Surfaces ----

# The rows and columns of the volcano dataset are 10 m apart
x <- 10 * seq_len(ncol(volcano))
y <- 10 * seq_len(nrow(volcano))

# Simulate an anomaly and drape it over the elevations
anomaly <- outer(y, x, function(y, x) cos(y / 260) * x / 100)
a <- zsurface(
  volcano, x, y,
  values = anomaly,
  cmap = "anomaly",
  limits = c(-6, 6),
  title = "a    Simulated field",
  label = "Anomaly"
)

# The elevations with the grid lines
b <- zsurface(
  volcano, x, y,
  wire = TRUE,
  title = "b    Elevation grid",
  label = "Elevation (m)"
)

# ---- Volumes ----

# Simulate a mineral grade that is highest at the centre of a cube
grade_at <- function(x, y, z) {
  exp(-(x + 0.6 * sin(2 * y))^2 - 0.7 * y^2 - z^2)
}
side <- seq(-2.4, 2.4, length.out = 29)
cube <- expand.grid(y = side, x = side, z = side)
grade <- array(grade_at(cube$x, cube$y, cube$z), dim = c(29, 29, 29))

# Three slices through the middle of the cube
c <- zvolume(
  grade, side, side, side,
  slices = list(x = 15, y = 15, z = 15),
  limits = c(0, 1),
  title = "c    Orthogonal slices",
  label = "Simulated grade"
)

# Only the blocks with a grade above 0.2
d <- zvolume(
  grade, side, side, side,
  type = "blocks",
  level = 0.2,
  limits = c(0, 1),
  title = "d    Grade above 0.2",
  label = "Simulated grade"
)

# The surface on which the grade is 0.2
e <- zvolume(
  grade, side, side, side,
  type = "iso",
  level = 0.2,
  lighting = TRUE,
  limits = c(0, 1),
  title = "e    Isosurface at 0.2",
  label = "Simulated grade"
)

# ---- Samples and boreholes ----

# Simulate the grade at 2400 random positions
set.seed(312)
samples <- matrix(runif(7200, -2, 2), ncol = 3)
f <- zobjects(
  points = samples,
  values = grade_at(samples[, 1], samples[, 2], samples[, 3]),
  limits = c(0, 1),
  size_mm = 0.52,
  down = TRUE, # Depth increases downwards
  title = "f    Samples and boreholes",
  label = "Simulated grade"
)

# Add two boreholes, at x = -1 and x = 1
for (x0 in c(-1, 1)) {
  survey <- zborehole(
    collar = c(x0, 0, 2.4), # The position of the top of the hole
    depth = 0:4,
    azimuth = 90,
    inclination = 10,
    section = rbind(c(-2, 0), c(2, 0))
  )
  # Measure the depth from the centre of the cube
  path <- cbind(survey$x, survey$y, survey$tvd - 2.4)
  # Join each position to the next one
  f <- zobjects(f, path, cbind(1:4, 2:5), width_mm = 0.7, colour = "#C54527")
}

# ---- Combine the panels ----

# Exaggerate the height of the two surfaces three times
fig <- zlayout(
  zcamera(a, exaggeration = 3), zcamera(b, exaggeration = 3), c,
  d, e, f,
  ncol = 3
)

# Save the figure (width and height in mm)
zsave(fig, "scenes.png", width = 210, height = 165, dpi = 180)
