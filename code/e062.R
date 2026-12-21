# zplot version 2.1.0.9034
# Direction of descent
# Aspect is the compass direction in which a slope faces. North is both 0° and
# 360°, so we need a circular palette that has the same colour at its two ends.
# With an ordinary palette, two slopes facing almost the same way could receive
# opposite colours.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zterrain(a, "aspect")
fig$palette <- hcl(h = seq(0, 360, length.out = 256), c = 55, l = 65)

zsave(fig, "e062.png", 124, 96, dpi = 225)
