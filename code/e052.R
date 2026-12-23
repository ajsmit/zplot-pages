# zplot version 2.1.0.9035
# Changing the denominator
# What percentage of the winds is in each sector? The answer depends on whether
# we include the calm observations in the total. Here we define speeds below two
# as calm and compare both versions. Always tell people which one you used.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
f <- function(k) zrose(speed, bearing, breaks = c(2, 5, 10, Inf), calm = 2, denominator = k, title = k)
fig <- zfigure(f("all"), f("moving"), ncol = 2, font = 8)

zsave(fig, "e052.png", 124, 96, dpi = 225)
