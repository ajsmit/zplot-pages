# Agreement among ensemble members
library(zplot)

# Count the available estimates
set.seed(95)
u <- seq(-2, 2, length.out = 40)
mu <- outer(u, u, function(y, x) sin(2 * x) * cos(y))
a <- replicate(12, mu + matrix(rnorm(length(mu), sd = .6), 40))
a[1:12, 1:10, 1:10] <- NA
n <- apply(is.finite(a), 1:2, sum)
f <- apply(a > 0, 1:2, sum, na.rm = TRUE) / n

# Make the rule visible
m <- apply(a, 1:2, mean, na.rm = TRUE)
p <- zplot(m, cmap = "anomaly", limits = c(-1.5, 1.5), label = "Mean simulated change")
keep <- n >= 9 & f >= .75
fig <- zstipple(p, keep, "At least 75% positive", by_position = TRUE) |>
  zhatch(n < 9, "Fewer than 9 runs", by_position = TRUE, colour = "white")

zsave(fig, "t10.png", 176, 115, dpi = 180)

# Change the denominator to all twelve runs. Count cells whose fraction changes and find the number retained under the original rule.
fixed <- apply(a > 0, 1:2, sum, na.rm = TRUE) / 12
print(c(changed = sum(fixed != f), retained = sum(keep)))
stopifnot(!any(keep[n < 9]))
