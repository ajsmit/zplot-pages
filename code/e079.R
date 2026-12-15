# Density of ternary observations
# Generate positive simulated masses and normalise each sample separately. Compare counts with the total sample size.
library(zplot)
set.seed(33)
parts <- matrix(rgamma(3000, shape = rep(c(4, 3, 2), each = 1000)), ncol = 3)
fig <- zternary(parts, normalise = TRUE, type = "density", labels = c("Sand", "Silt", "Clay"))
stopifnot(sum(fig$counts) == 1000)

zsave(fig, "e079.png", 168, 121, dpi = 165)
