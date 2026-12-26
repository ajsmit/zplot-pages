# zplot version 2.1.0.9037
# A simulated excavation
# How much soil would we remove if we lowered a circular area by 2 m? We compare
# the new surface with the original one, cell by cell, and calculate the volume.
# The cut is 29,000 cubic metres and the fill is zero, because we added no
# material.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
b <- a
patch <- outer(y, x, function(y, x) (x - 250)^2 + (y - 430)^2 < 70^2)
b$z[patch] <- b$z[patch] - 2
fig <- zterrain(b, "difference", reference = a)
print(fig$volume)

zsave(fig, "e064.png", 124, 96, dpi = 225)
