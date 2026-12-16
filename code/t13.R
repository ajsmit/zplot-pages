# zplot version 2.1.0.9007
# Plotting warm events with gaps in the record
library(zplot)

# Make one table of days and one of events
library(tidyverse)

# Forty days with two warm periods
anomaly <- c(rep(0, 5), 2:5, 4:2, rep(0, 10), 2:6, 5:2, rep(0, 9))
# One missing day
anomaly[17] <- NA
# One row per day
d <- tibble(
  t = as.Date("2024-02-10") + 0:39,
  temp = 16 + anomaly,
  seas = 16,
  thresh = 17.5
)
# One row per event
e <- tibble(
  date_start = as.Date(c("2024-02-15", "2024-03-03")),
  date_peak = as.Date(c("2024-02-18", "2024-03-07")),
  date_end = as.Date(c("2024-02-21", "2024-03-11")),
  intensity_max = c(5, 6)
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
e |>
  # Include the first and the last day
  mutate(duration = as.integer(date_end - date_start) + 1) |>
  # Add the daily observation at the peak of each event
  left_join(d, by = join_by(date_peak == t)) |>
  mutate(daily_anomaly = temp - seas) |>
  select(date_peak, duration, intensity_max, daily_anomaly)
