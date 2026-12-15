# Strikes and dips
# Add simulated bedding measurements at three survey positions. The numerical labels give dip angles.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zsymbol(a, c(120, 310, 480), c(230, 500, 620), "bedding", size = 6, strike = c(30, 75, 120), dip = c(15, 30, 55), colour = "white")

zsave(fig, "e069.png", 168, 121, dpi = 165)
