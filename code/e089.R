# zplot version 2.1.0.9032
# A skewed temperature sounding
# Meteorologists use a skewed temperature diagram to study a vertical profile of
# the atmosphere. Compare the simulated temperature with the dew point. Where
# the two lines are close together, the air is nearly saturated and clouds are
# more likely.
library(zplot)
p <- c(1000, 925, 850, 700, 600, 500, 400, 300, 250, 200)
a <- c(26, 21, 17, 8, 1, -8, -21, -36, -44, -55)
fig <- zskewt(p, a, a - c(3, 1, 2, 9, 12, 8, 6, 4, 7, 9))

zsave(fig, "e089.png", 118, 113, dpi = 240)
