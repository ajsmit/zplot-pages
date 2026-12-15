# Plotting warm events with gaps in the record
library(zplot)

# Make one table of days and one of events
# Forty days with two warm periods
t <- as.Date("2024-02-10") + 0:39
a <- c(rep(0, 5), 2:5, 4:2, rep(0, 10), 2:6, 5:2, rep(0, 9))
# One missing day
a[17] <- NA
# One row per day
d <- data.frame(t = t, temp = 16 + a, seas = 16, thresh = 17.5)
# One row per event
e <- data.frame(
  date_start = t[c(6, 23)], date_peak = t[c(9, 27)],
  date_end = t[c(12, 31)], intensity_max = c(5, 6)
)

# Draw the daily record and the event peaks
# Combine the two tables
events <- zevents(e, d)
# Daily temperatures above the threshold
flame <- zflame(events, title = "Daily measurements")
# Peak intensity of each event
peak <- zlolli(events, by = "peak", top = 1, label = "Peak anomaly (°C)")
fig <- zfigure(flame, peak, ncol = 1, font = 8)

zsave(fig, "t13.png", 176, 115, dpi = 180)

# Calculate the duration of each event, and include both the first and the last
# day. Then check that the peak intensities in the event table agree with the
# daily record.
# Include the first and the last day
print(as.integer(e$date_end - e$date_start) + 1)
# Find the peak dates in the daily table
j <- match(e$date_peak, d$t)
stopifnot(all(d$temp[j] - d$seas[j] == e$intensity_max))
