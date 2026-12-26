# zplot version 2.1.0.9037
# Analytic test in a local Cartesian frame. Coordinates are in metres.
library(zplot)
library(zplot3d)
x <- y <- seq(0, 120, 3)
z <- seq(0, 90, 3)
t <- 0:10
u <- array(rep(60 - y, length(x) * length(z)), c(length(y), length(x), length(z)))
v <- -aperm(u, c(2, 1, 3))
w <- u * 0 + 7
angle <- 2 * pi * (0:6) / 7
seeds <- cbind(60 + 33 * cos(angle), 60 + 33 * sin(angle), 5)
a <- zflow3d(u, v, w, x, y, z, seeds, .02, 500, width = 6)
vary <- function(field) simplify2array(lapply(t, function(k) field * (1 - k / 10)))
b <- zflow3d(vary(u), vary(v), simplify2array(rep(list(w), length(t))),
  x, y, z, seeds, .02, 500,
  time = t, width = 6
)
check <- function(paths, turn) {
  end <- paths[paths$segment == 500, ]
  stopifnot(
    nrow(end) == 7, max(abs(end$xend - 60 - 33 * cos(angle + turn))) < 1e-5,
    max(abs(end$yend - 60 - 33 * sin(angle + turn))) < 1e-5, max(abs(end$zend - 75)) < 1e-8
  )
}
check(a, 10)
check(b, 5)
steps <- c("5 m" = "#42DFE0", "19 m" = "#A8F4CB", "33 m" = "#F8EC98", "47 m" = "#FAAA57", "61 m" = "#FF6064", "75 m" = "#FB80D0")
radial <- sqrt(u^2 + v^2)
view <- function(flow) {
  flow$colour <- colorRampPalette(steps)(500)[flow$segment]
  zlandscape(matrix(0, length(x), length(y)), 3,
    width = 2480, breaks = c(-1, 1), colours = c("#102E52", "#18466A"),
    ambient = 1, rays = 0, altitude = 19, bearing = -14, perspective = .22, exaggeration = 1,
    medium = list(
      zmedium(radial, x, y, z, level = 33, colour = "#6BBBC9", opacity = .16),
      zmedium(radial, x, y, z, level = 15, colour = "#338ACF", opacity = .32)
    ),
    traces = flow
  )
}
page <- zplate(
  "A    /    Steady rotation    ·    streamlines" = view(a),
  "B    /    Slowing rotation    ·    particle paths" = view(b),
  title = "Rising through a rotating flow", subtitle = "05     /     ANALYTICAL TEST     +     THREE VELOCITY COMPONENTS",
  tag = "IDEALISED FLOW     /     10 SECONDS", background = "#08192A", ink = "#FEF8E4", accent = "#51CFD5",
  key = steps, caption = c(
    "Seven starting positions at a radius of 33 m   /   Upward velocity 7 m/s   /   Time step 0.02 s   /   Cylinders at radii of 15 and 33 m",
    "Angular velocity is 1 rad/s in A and decreases linearly from 1 to 0 rad/s in B. Colour shows height. The analytic angular displacements are 10 and 5 radians."
  )
)
zsave(page, "agulhas-rotation.pdf", 420, 297, dpi = 320)
zsave(page, "agulhas-rotation.png", 420, 297, dpi = 135)
