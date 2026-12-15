# A normal quantile comparison
# Sort one species by length. Compare empirical quantiles with a normal distribution fitted by the sample mean and standard deviation.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
a <- sort(x[g == "versicolor"])
fig <- zplot(qnorm(ppoints(a)), a, type = "scatter", xlab = "Standard normal quantile", ylab = "Length (cm)") |> zreference(mean(a), sd(a))

zsave(fig, "e029.png", 168, 121, dpi = 165)
