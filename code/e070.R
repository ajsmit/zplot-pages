# A fault crossing a survey
# Compare a toothed fault with a plain geological contact. The linework is simulated and bears no geological interpretation for the cone.
library(zplot)
h <- volcano[nrow(volcano):1, ]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), units = "m", aspect = "equal", xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zline(a, c(40, 260, 580), c(120, 430, 670), "fault", colour = "white") |> zline(c(40, 270, 550), c(330, 640, 770), "contact", colour = "white")

zsave(fig, "e070.png", 168, 121, dpi = 165)
