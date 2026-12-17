# zplot version 2.1.0.9015
# Density of ternary observations
# With 1,000 samples in a ternary diagram, the points overlap and we can no
# longer judge how many there are. We count them in small areas instead. The
# masses are simulated and converted to proportions separately for each sample.
library(zplot)
set.seed(33)
parts <- matrix(rgamma(3000, shape = rep(c(4, 3, 2), each = 1000)), ncol = 3)
fig <- zternary(parts, normalise = TRUE, type = "density", labels = c("Sand", "Silt", "Clay"))
stopifnot(sum(fig$counts) == 1000)

zsave(fig, "e079.png", 124, 96, dpi = 225)
