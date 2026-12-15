# Seasonal flowering observations
# Bin simulated observation days within a year. Wrapping December and January keeps the seasonal boundary continuous.
library(zplot)
set.seed(108)
d <- rnorm(300, 360, 46) %% 365
fig <- zpolar(d, type = "histogram", period = 365, breaks = seq(0, 365, length.out = 25), title = "Observations by day of year")

zsave(fig, "e080.png", 168, 121, dpi = 165)
