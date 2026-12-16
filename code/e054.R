# zplot version 2.1.0.9009
# A daily activity cycle
# An activity cycle has no beginning or end, because midnight is both hour 0 and
# hour 24. By plotting the simulated activity around a circle, we show 23:00
# next to 01:00. The distance from the centre represents the level of activity.
library(zplot)
hour <- 0:24
activity <- 5 + 3 * cos((hour - 6) * pi / 12)
fig <- zpolar(hour, activity, period = 24, type = "line", title = "Activity by hour")

zsave(fig, "e054.png", 124, 96, dpi = 225)
