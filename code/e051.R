# zplot version 2.1.0.9018
# Bearings across north
# Bearings of 359° and 1° are only 2° apart, although the numbers are far from
# each other. In this wind rose the first sector is centred on north, so both
# bearings are counted together. The winds are simulated and come mostly from
# the north.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
fig <- zrose(speed, bearing, breaks = c(0, 2, 4, 8, Inf), sectors = 12)

zsave(fig, "e051.png", 124, 96, dpi = 225)
