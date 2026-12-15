# Agreement among ensemble members
library(zplot)

# Count the available runs
# Make the random numbers reproducible
set.seed(95)
u <- seq(-2, 2, length.out = 40)
# One spatial pattern with 12 noisy runs
mu <- outer(u, u, function(y, x) sin(2 * x) * cos(y))
a <- replicate(12, mu + matrix(rnorm(length(mu), sd = .6), 40))
# Remove ten runs from one corner
a[1:12, 1:10, 1:10] <- NA
# Count the available runs, then the fraction above zero
n <- apply(is.finite(a), 1:2, sum)
f <- apply(a > 0, 1:2, sum, na.rm = TRUE) / n

# Draw the rule on the map
# The mean of the available runs
m <- apply(a, 1:2, mean, na.rm = TRUE)
p <- zplot(m, cmap = "anomaly", limits = c(-1.5, 1.5), label = "Mean simulated change")
# Enough runs, and enough agreement
keep <- n >= 9 & f >= .75
# Dots for agreement, hatching for too few runs
fig <- zstipple(p, keep, "At least 75% positive", by_position = TRUE) |>
  zhatch(n < 9, "Fewer than 9 runs", by_position = TRUE, colour = "white")

zsave(fig, "t10.png", 176, 115, dpi = 180)

# Divide by all 12 runs instead of the available runs. In how many cells does
# the fraction change? How many cells have dots under the original rule?
# Divide by all 12 runs
fixed <- apply(a > 0, 1:2, sum, na.rm = TRUE) / 12
print(c(changed = sum(fixed != f), retained = sum(keep)))
# No dots where there are too few runs
stopifnot(!any(keep[n < 9]))
