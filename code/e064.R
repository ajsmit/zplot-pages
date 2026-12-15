# A simulated excavation
# Lower a circular patch by two metres and compare cell heights with the original surface. Inspect the cut and fill volumes.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
b <- a
patch <- outer(y, x, function(y, x) (x - 250)^2 + (y - 430)^2 < 70^2)
b$z[patch] <- b$z[patch] - 2
fig <- zterrain(b, "difference", reference = a)
print(fig$volume)

zsave(fig, "e064.png", 168, 121, dpi = 165)
