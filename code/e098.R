# zplot version 2.1.0.9034
# Two measures of spread
# Old Faithful has short and long eruptions. The large panel shows how the
# waiting time is related to the duration of the eruption, and the two small
# panels show the distribution of each variable. We use zlayout() to give the
# main relationship more space.
library(zplot)
x <- faithful$eruptions
y <- faithful$waiting
fig <- zlayout(c("AB", "AC"), A = zplot(x, y, type = "scatter") |>
  zlabels(xlab = "Duration", ylab = "Wait"), B = zdistribution(x, "empirical", xlab = "Duration (min)"), C = zdistribution(y, "empirical", xlab = "Wait (min)"))

zsave(fig, "e098.png", 130, 104, dpi = 215)
