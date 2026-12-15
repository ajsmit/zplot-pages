# Rotating currents
# Plot eastward and northward components over their combined speed. Arrows indicate the direction of flow.
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x), label = "Simulated speed")
fig <- zvectors(p, u, v, spacing_mm = 9, colour = "white")

zsave(fig, "e057.png", 168, 121, dpi = 165)
