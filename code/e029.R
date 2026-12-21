# zplot version 2.1.0.9034
# A normal quantile comparison
# Are the petal lengths of versicolor approximately normal? We sort the lengths
# and plot them against the quantiles of a normal distribution. If the data were
# normal, the points would follow the line closely. Look at the two ends, where
# departures are easiest to see.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
a <- sort(x[g == "versicolor"])
fig <- zplot(qnorm(ppoints(a)), a, type = "scatter") |>
  zlabels(xlab = "Standard normal quantile", ylab = "Length (cm)") |>
  zreference(mean(a), sd(a))

zsave(fig, "e029.png", 124, 96, dpi = 225)
