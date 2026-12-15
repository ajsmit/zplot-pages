# An externally supplied warm episode
# Use a supplied event window with daily observations and seasonal thresholds. Check that the peak date agrees with the maximum.
library(zplot)
t <- as.Date("2024-02-20") + 0:19
v <- 15 + 4 * exp(-((1:20 - 10) / 4)^2)
e <- data.frame(date_start = t[7], date_end = t[13], date_peak = t[10], intensity_max = 4)
a <- zevents(e, data.frame(t = t, temp = v, seas = 15, thresh = 17))
fig <- zflame(a, title = "Simulated warm episode")

zsave(fig, "e048.png", 168, 121, dpi = 165)
