# zplot version 2.1.0.9037
# Rotating currents
# We begin with a simple flow that rotates around a centre. The arrows show the
# direction in which the water moves, and the colours show its speed. Where is
# the flow fastest, and where does it stop?
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x)) |> zlabels(label = "Simulated speed")
fig <- zvectors(p, u, v, spacing_mm = 9, colour = "white")

zsave(fig, "e057.png", 124, 96, dpi = 225)
