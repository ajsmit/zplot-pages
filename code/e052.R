# Changing the denominator
# Classify speeds below two as calm. Compare frequencies among all observations and among moving observations alone.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
f <- function(k) zrose(speed, bearing, calm = 2, denominator = k, title = k)
fig <- zfigure(f("all"), f("moving"), ncol = 2, font = 8)

zsave(fig, "e052.png", 168, 121, dpi = 165)
