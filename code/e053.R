# Time-weighted directions
# Give alternate simulated observations three times the duration. Compare sector totals with the sum of observation durations.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
w <- rep(c(1, 3), 200)
fig <- zrose(speed, bearing, weights = w, denominator = "count", title = "Exposure by direction")
print(sum(w))

zsave(fig, "e053.png", 168, 121, dpi = 165)
