# zplot version 2.1.0.9037
# Irregular time intervals
# Some quantities stay constant until the next reading arrives, and a sloping
# line would be misleading. A step plot shows these changes correctly. The code
# multiplies each rate by its duration and adds the results to obtain the total
# exposure.
library(zplot)
edges <- c(0, 2, 5, 11, 12, 18, 24)
rate <- c(.5, .9, .4, .1, .7, .2)
print(sum(diff(edges) * rate))
fig <- zplot(edges, rate, type = "step") |> zlabels(xlab = "Hour", ylab = "Rate per hour")

zsave(fig, "e044.png", 124, 96, dpi = 225)
