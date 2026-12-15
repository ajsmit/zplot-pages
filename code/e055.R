# A circular interval
# Represent the seasonal range of simulated abundance with radial intervals. Specify the period explicitly in months.
library(zplot)
month <- 0:11
a <- 5 + 2 * cos(month * pi / 6)
fig <- zpolar(month, a + 1, lower = a - 1, type = "interval", period = 12, title = "Monthly abundance ranges")

zsave(fig, "e055.png", 168, 121, dpi = 165)
