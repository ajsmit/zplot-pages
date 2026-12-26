# zplot version 2.1.0.9037
# Plotting warm events with gaps in the record
library(zplot)

# Make one table of days and one of events
# Forty days with two warm periods
anomaly <- c(rep(0, 5), 2:5, 4:2, rep(0, 10), 2:6, 5:2, rep(0, 9))
# One missing day
anomaly[17] <- NA
# One row per day
d <- data.frame(
  t = as.Date("2024-02-10") + 0:39,
  temp = 16 + anomaly,
  seas = 16,
  thresh = 17.5
)
# One row per event
e <- data.frame(
  date_start = as.Date(c("2024-02-15", "2024-03-03")),
  date_peak = as.Date(c("2024-02-18", "2024-03-07")),
  date_end = as.Date(c("2024-02-21", "2024-03-11")),
  intensity_max = c(5, 6)
)

# Draw the daily record and the event peaks
# Check the gap
d$t[is.na(d$temp)]
e[, c("date_start", "date_peak", "date_end")]
events <- zevents(e, d)

# Inspect daily temperatures
flame <- zflame(events, title = "Daily measurements")
print(flame)

# Compare peak anomalies
peak <- zlolli(events, by = "peak", top = 1, label = "Peak anomaly (°C)")
fig <- zfigure(flame, peak, ncol = 1, font = 8)


zsave(fig, "t13.png", 176, 115, dpi = 180)

# Calculate the duration of each event, and include both the first and the last
# day. Then check that the peak intensities in the event table agree with the
# daily record.
# Include the first and the last day
e$duration <- as.integer(e$date_end - e$date_start) + 1
# Add the daily observation at the peak of each event
peaks <- merge(e, d, by.x = "date_peak", by.y = "t")
peaks$daily_anomaly <- peaks$temp - peaks$seas
peaks[c("date_peak", "duration", "intensity_max", "daily_anomaly")]

# How do we label the anomaly?
difference <- d$temp - d$seas
unit_label <- zlabel(expression(Delta * T), "degC")
daily <- zplot(d$t, difference, type = "line") |>
  zlabels(xlab = "Date", ylab = unit_label)
zsave(daily, "lesson13-units.png", 154, 101, dpi = 215)
