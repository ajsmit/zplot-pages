# What does grey mean?
library(zplot)

# Separate the domain from the measurements
x <- 1:50
y <- 1:36
inside <- outer(y, x, function(y, x) x < 39 + 5 * sin(y / 6))
a <- outer(y, x, function(y, x) round(10 + 8 * cos((x + y) / 6)))
a[!inside] <- NA
a[12:22, 14:18] <- NA
a[5:10, 7:13] <- 0

# Mark the failed strip
p <- zplot(a, coords = list(y = y, x = x), limits = c(0, 18), label = "Count", missing = "#E2EAED")
fig <- zmissing(p, domain = inside, by_position = TRUE, cross = TRUE, label = "Instrument gap")

zsave(fig, "t04.png", 176, 115, dpi = 180)

# Calculate the fraction of the survey with valid counts. How would including the area outside the survey affect the denominator?
coverage <- sum(is.finite(a) & inside) / sum(inside)
print(c(coverage = coverage, zeroes = sum(a == 0, na.rm = TRUE)))
stopifnot(sum(is.na(a) & inside) == 11 * 5)
