# Bearings across north
# Use circular bins centred on north so observations near 359 and 1 degrees fall together. The simulated bearing uses a common north reference.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
fig <- zrose(speed, bearing, breaks = c(0, 2, 4, 8, Inf), sectors = 12)

zsave(fig, "e051.png", 168, 121, dpi = 165)
