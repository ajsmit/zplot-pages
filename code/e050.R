# zplot version 2.1.0.9033
# Ranking supplied events
# Which of the five simulated events was the most intense? The left panel sorts
# them by intensity. The right panel places the same events on a calendar, where
# you can see when they occurred. Each view answers a different question.
library(zplot)
t <- as.Date("2021-01-01") + c(4, 21, 52, 102, 122)
e <- data.frame(date_start = t, date_end = t + 6, date_peak = t + 3, intensity_max = c(3.7, 2.8, 4.2, 1.9, 3.3))
a <- zevents(e)
fig <- zfigure(zlolli(a, by = "rank"), zlolli(a, by = "peak"), ncol = 2, font = 8)

zsave(fig, "e050.png", 124, 96, dpi = 225)
