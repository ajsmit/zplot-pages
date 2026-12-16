# zplot version 2.1.0.9010
# A circular interval
# The same circular axis works for the months of a year. Each bar shows the
# range of simulated abundance in one month. We set period = 12, since zplot
# would otherwise assume that a full circle is 360 units.
library(zplot)
month <- 0:11
a <- 5 + 2 * cos(month * pi / 6)
fig <- zpolar(month, a + 1, lower = a - 1, type = "interval", period = 12, title = "Monthly abundance ranges")

zsave(fig, "e055.png", 124, 96, dpi = 225)
