# A cold spell across leap day
# Preserve the sign of a negative anomaly and supply the lower threshold. Inspect 29 February on the calendar axis.
library(zplot)
t <- as.Date("2024-02-20") + 0:19
v <- 15 - 4 * exp(-((1:20 - 10) / 4)^2)
e <- data.frame(date_start = t[7], date_end = t[13], date_peak = t[10], intensity_max = -4)
a <- zevents(e, data.frame(t = t, temp = v, seas = 15, thresh = 13), cold = TRUE)
fig <- zflame(a, title = "Simulated cold episode")

zsave(fig, "e049.png", 168, 121, dpi = 165)
