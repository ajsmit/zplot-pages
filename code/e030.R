# Uncertainty in a median
# Simulate bootstrap medians within each species using independent draws of plants. The bars show the central 95 percent of the simulated estimates.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
set.seed(17)
m <- sapply(split(x, g), function(v) replicate(999, median(sample(v, replace = TRUE))))
q <- apply(m, 2, quantile, c(.025, .5, .975))
fig <- zinterval(1:3, q[2, ], ymin = q[1, ], ymax = q[3, ], xlab = "1 setosa      2 versicolor      3 virginica", ylab = "Median petal length (cm)")

zsave(fig, "e030.png", 168, 121, dpi = 165)
