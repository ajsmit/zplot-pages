# Ranking supplied events
# Rank simulated events by maximum intensity. Keep the event dates for comparing the same five records in calendar order.
library(zplot)
t <- as.Date("2021-01-01") + c(4, 21, 52, 102, 122)
e <- data.frame(date_start = t, date_end = t + 6, date_peak = t + 3, intensity_max = c(3.7, 2.8, 4.2, 1.9, 3.3))
a <- zevents(e)
fig <- zfigure(zlolli(a, by = "rank"), zlolli(a, by = "peak"), ncol = 2, font = 8)

zsave(fig, "e050.png", 168, 121, dpi = 165)
