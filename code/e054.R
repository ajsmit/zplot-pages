# A daily activity cycle
# Close a cyclic line at midnight using a repeated endpoint. The radius represents simulated activity.
library(zplot)
hour <- 0:24
activity <- 5 + 3 * cos((hour - 6) * pi / 12)
fig <- zpolar(hour, activity, period = 24, type = "line", title = "Activity by hour")

zsave(fig, "e054.png", 168, 121, dpi = 165)
