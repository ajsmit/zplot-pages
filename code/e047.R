# zplot version 2.1.0.9003
# Model spread with missing members
# Two of the 12 simulated ensemble members have no data for the first ten days.
# With support = .7, we calculate the percentiles only on days when at least 70%
# of the members are available. Ten of the 12 members are enough (83%), so the
# figure has no gap at the beginning.
library(zplot)
set.seed(5)
t <- 1:80
a <- replicate(12, sin(t / 10) + rnorm(80, sd = .3))
a[1:10, 1:2] <- NA
fig <- zensemble(t, a, support = .7, xlab = "Day", ylab = "Simulated anomaly")

zsave(fig, "e047.png", 124, 96, dpi = 225)
