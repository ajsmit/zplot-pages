# zplot version 2.1.0.9038
# Paired differences
# Do two methods of measurement agree? We plot the difference between each pair
# against the mean of the pair. The central line is the mean difference, and the
# outer lines are 1.96 standard deviations on either side. The second set of
# measurements is simulated.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
set.seed(32)
b <- x + rnorm(length(x), .1, .18)
d <- b - x
fig <- zplot((b + x) / 2, d, type = "scatter") |>
  zlabels(xlab = "Pair mean (cm)", ylab = "Difference (cm)")
for (v in c(-1.96, 0, 1.96)) fig <- zreference(fig, mean(d) + v * sd(d), linetype = 2)

zsave(fig, "e028.png", 124, 96, dpi = 225)
