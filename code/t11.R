# zplot version 2.1.0.9032
# Current arrows and wind barbs
library(zplot)

# Make a flow with a known direction
x <- -10:10
# Eastward and northward components
u <- outer(x, x, function(y, x) -y)
v <- outer(x, x, function(y, x) x)
# Speed, whatever the direction
speed <- sqrt(u^2 + v^2)
# Components 5 units east of the centre
print(c(east = u[11, 16], north = v[11, 16]))

# Compare the two symbols
# Plot the speed
p <- zplot(speed, coords = list(y = x, x = x), label = "Speed",
           units = "kn", cmap = "tide")
print(p)

# Add arrows
a <- zvectors(p, u, v, units = "kn", reference = 5, length_mm = 3, key = FALSE,
              spacing_mm = 10, colour = "white")
print(a)

# Compare the wind convention
b <- zbarbs(p, u, v, spacing_mm = 10, colour = "white", units = "knots")
fig <- zfigure(zlabels(a, title = "Current arrows"),
               zlabels(b, title = "Wind barbs"), ncol = 2, share = TRUE, font = 9) |>
  zlabels(caption = "An arrow 3 mm long represents 5 knots.")


zsave(fig, "t11.png", 176, 115, dpi = 180)

# Calculate the compass bearing towards which the flow moves, and convert it to
# the bearing from which a wind would come. What should we do with a calm
# station?
# The bearing towards which the flow moves
to <- (atan2(u, v) * 180 / pi) %% 360
# Calm stations have no direction
to[speed == 0] <- NA
# The opposite bearing, for wind
from <- (to + 180) %% 360
stopifnot(to[11, 16] == 0, from[11, 16] == 180, is.na(from[11, 11]))
