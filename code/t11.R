# Which way is the wind blowing?
library(zplot)

# Construct an anticlockwise flow
x <- -10:10
u <- outer(x, x, function(y, x) -y + 0 * x)
v <- outer(x, x, function(y, x) x + 0 * y)
speed <- sqrt(u^2 + v^2)
print(c(east = u[11, 16], north = v[11, 16]))

# Compare arrows with barbs
p <- zplot(speed, coords = list(y = x, x = x), label = "Speed (kn)", units = "kn", cmap = "tide")
a <- zvectors(p, u, v, units = "kn", reference = 5, spacing_mm = 10, colour = "white")
b <- zbarbs(p, u, v, spacing_mm = 10, colour = "white", units = "kn")
fig <- zfigure(a, b, ncol = 2, share = TRUE, title = "Flow arrows and wind barbs", font = 9)

zsave(fig, "t11.png", 176, 115, dpi = 180)

# Derive the compass bearing towards which the flow travels and convert the bearing to the wind source. How should you handle a calm station?
to <- (atan2(u, v) * 180 / pi) %% 360
to[speed == 0] <- NA
from <- (to + 180) %% 360
stopifnot(to[11, 16] == 0, from[11, 16] == 180, is.na(from[11, 11]))
