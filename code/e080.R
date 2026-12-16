# zplot version 2.1.0.9002
# Seasonal flowering observations
# Many simulated plants flower around the end of December, and an ordinary
# histogram would divide the flowering season between its two ends. On a
# circular axis, 31 December is next to 1 January and we see one continuous
# season.
library(zplot)
set.seed(108)
d <- rnorm(300, 360, 46) %% 365
fig <- zpolar(d, type = "histogram", period = 365, breaks = seq(0, 365, length.out = 25), title = "Observations by day of year")

zsave(fig, "e080.png", 124, 96, dpi = 225)
