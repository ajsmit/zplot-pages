# Two measures of spread
# Place a joint portrait beside marginal cumulative distributions. Use a named two-row span to give the relationship more room.
library(zplot)
x <- faithful$eruptions
y <- faithful$waiting
fig <- zlayout(c("AB", "AC"), A = zplot(x, y, type = "scatter", xlab = "Duration", ylab = "Wait"), B = zempirical(x, xlab = "Duration (min)"), C = zempirical(y, xlab = "Wait (min)"))

zsave(fig, "e098.png", 168, 121, dpi = 165)
