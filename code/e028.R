# Paired differences
# Plot differences against pair means for simulated replicate measurements. The dashed limits use the sample standard deviation of differences.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
set.seed(32)
b <- x + rnorm(length(x), .1, .18)
d <- b - x
fig <- zplot((b + x) / 2, d, type = "scatter", xlab = "Pair mean (cm)", ylab = "Difference (cm)")
for (v in c(-1.96, 0, 1.96)) fig <- zreference(fig, mean(d) + v * sd(d), lty = 2)

zsave(fig, "e028.png", 168, 121, dpi = 165)
