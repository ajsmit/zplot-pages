# Irregular time intervals
# Plot a simulated rate that changes only when a new reading arrives. Calculate total exposure from durations and rates.
library(zplot)
edges <- c(0, 2, 5, 11, 12, 18, 24)
rate <- c(.5, .9, .4, .1, .7, .2)
print(sum(diff(edges) * rate))
fig <- zstairs(edges, rate, xlab = "Hour", ylab = "Rate per hour")

zsave(fig, "e044.png", 168, 121, dpi = 165)
