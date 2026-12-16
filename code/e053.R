# zplot version 2.1.0.9007
# Time-weighted directions
# Observations do not always represent the same length of time. We give every
# second observation three times the duration of the others and add the
# durations in each direction. The total of all the sectors must equal the sum
# of the durations that the code prints.
library(zplot)
set.seed(53)
speed <- rgamma(400, shape = 2, scale = 2)
bearing <- (rnorm(400, 355, 32)) %% 360
w <- rep(c(1, 3), 200)
fig <- zrose(speed, bearing, weights = w, denominator = "count", title = "Exposure by direction")
print(sum(w))

zsave(fig, "e053.png", 124, 96, dpi = 225)
