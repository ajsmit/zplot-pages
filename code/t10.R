# zplot version 2.1.0.9034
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
# Number of available runs in each cell
n <- apply(!is.na(a), 1:2, sum)
# Fraction of the available runs above zero
f <- apply(a > 0, 1:2, mean, na.rm = TRUE)
m <- apply(a, 1:2, mean, na.rm = TRUE)
keep <- n >= 9 & f >= 0.75

# Draw the rule on the map
# Locate the smallest sample
table(n)
p <- zplot(m, cmap = "anomaly", limits = c(-1.5, 1.5)) |>
  zlabels(label = "Mean simulated change")
print(p)

# Show agreement
agreement <- zstipple(p, keep, "At least 75% positive", by_position = TRUE)
print(agreement)

# Identify poor coverage
fig <- zhatch(agreement, n < 9, "Fewer than 9 runs",
  by_position = TRUE, colour = "white"
)


zsave(fig, "t10.png", 176, 115, dpi = 180)

# Divide by all 12 runs instead of the available runs. In how many cells does
# the fraction change? How many cells have dots under the original rule?
# Divide by all 12 runs
fixed <- apply(a > 0, 1:2, sum, na.rm = TRUE) / 12
# Cells in which the fraction changes (allow for rounding error)
sum(abs(fixed - f) > 1e-9)
# Cells with dots under the original rule
sum(keep)
# No dots where there are too few runs
stopifnot(!any(keep[n < 9]))

# How much does the ensemble vary along a row?
runs <- a[20, , ]
lo <- apply(runs, 1, min)
hi <- apply(runs, 1, max)
centre <- rowMeans(runs)
range_plot <- zribbon(u, centre, lo, hi)
members <- zdistribution(runs[20, ], "empirical", rug = TRUE)
comparison <- zfigure(range_plot, members, ncol = 2, font = 9)
zsave(comparison, "lesson10-spread.png", 176, 101, dpi = 215)
