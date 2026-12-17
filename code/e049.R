# zplot version 2.1.0.9020
# A cold spell across leap day
# A cold spell is the reverse of a warm event, so the anomaly is negative and
# the threshold is below the seasonal mean. We set cold = TRUE to shade the area
# below the threshold. The record includes 29 February 2024, which must appear
# on the date axis.
library(zplot)
t <- as.Date("2024-02-20") + 0:19
v <- 15 - 4 * exp(-((1:20 - 10) / 4)^2)
e <- data.frame(date_start = t[7], date_end = t[13], date_peak = t[10], intensity_max = -4)
a <- zevents(e, data.frame(t = t, temp = v, seas = 15, thresh = 13), cold = TRUE)
fig <- zflame(a, title = "Simulated cold episode")

zsave(fig, "e049.png", 124, 96, dpi = 225)
