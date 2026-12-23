# zplot version 2.1.0.9035
# An externally supplied warm episode
# We normally detect warm events with another package and use zplot only to draw
# the figure. Here the event, daily temperatures, seasonal mean and threshold
# are all simulated. Check that the peak date in the event table is also the
# warmest day of the record.
library(zplot)
t <- as.Date("2024-02-20") + 0:19
v <- 15 + 4 * exp(-((1:20 - 10) / 4)^2)
e <- data.frame(date_start = t[7], date_end = t[13], date_peak = t[10], intensity_max = 4)
a <- zevents(e, data.frame(t = t, temp = v, seas = 15, thresh = 17))
fig <- zflame(a, title = "Simulated warm episode")

zsave(fig, "e048.png", 124, 96, dpi = 225)
