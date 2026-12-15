# Model spread with missing members
# Remove the first ten readings from two simulated members. Require sufficient coverage for each percentile estimate.
library(zplot)
set.seed(5)
t <- 1:80
a <- replicate(12, sin(t / 10) + rnorm(80, sd = .3))
a[1:10, 1:2] <- NA
fig <- zensemble(t, a, support = .7, xlab = "Day", ylab = "Simulated anomaly")

zsave(fig, "e047.png", 168, 121, dpi = 165)
