# zplot version 2.1.0.9033
# Uncertainty in a median
# How certain are we about a median? We draw 999 bootstrap samples from each
# species, calculate the median of each sample, and show the middle 95% of the
# results. An interval can be very narrow when many flowers have the same
# length.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
set.seed(17)
m <- sapply(split(x, g), function(v) replicate(999, median(sample(v, replace = TRUE))))
q <- apply(m, 2, quantile, c(.025, .5, .975))
fig <- zinterval(1:3, q[2, ], ymin = q[1, ], ymax = q[3, ], xlab = "1 setosa      2 versicolor      3 virginica", ylab = "Median petal length (cm)")

zsave(fig, "e030.png", 124, 96, dpi = 225)
