# zplot version 2.1.0.9036
# Changing the illumination
# The same hill can look different when we change the position of the light. One
# panel is lit from the north-west and the other from the south-east. For many
# people light from the south-east makes a crater look like a hill. The
# elevations are identical.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
f <- function(az) zterrain(a, "relief", azimuth = az, altitude = 35)
fig <- zfigure(f(315), f(135), ncol = 2, title = "North-west and south-east illumination")

zsave(fig, "e063.png", 124, 96, dpi = 225)
