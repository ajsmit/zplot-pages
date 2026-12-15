# How long did the warm spell last?
library(zplot)

# Separate daily measurements from events
t <- as.Date("2024-02-10") + 0:39
a <- c(rep(0, 5), 2:5, 4:2, rep(0, 10), 2:6, 5:2, rep(0, 9))
a[17] <- NA
d <- data.frame(t = t, temp = 16 + a, seas = 16, thresh = 17.5)
e <- data.frame(
  date_start = t[c(6, 23)], date_peak = t[c(9, 27)],
  date_end = t[c(12, 31)], intensity_max = c(5, 6)
)

# Link peaks to the record
events <- zevents(e, d)
flame <- zflame(events, title = "Daily measurements")
peak <- zlolli(events, by = "peak", top = 1, label = "Peak anomaly (°C)")
fig <- zfigure(flame, peak, ncol = 1, font = 8)

zsave(fig, "t13.png", 176, 115, dpi = 180)

# Calculate the inclusive duration of each event. Check the intensities at the supplied peak dates against the daily series.
print(as.integer(e$date_end - e$date_start) + 1)
j <- match(e$date_peak, d$t)
stopifnot(all(d$temp[j] - d$seas[j] == e$intensity_max))
