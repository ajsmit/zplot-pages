# zplot version 2.1.0.9035
# Residuals at withheld stations
# To test an interpolation, we keep some of the observations aside. We withhold
# every fifth station, predict its value from the remaining stations, and plot
# the predictions against the observations. Points on the dashed line are
# perfect predictions.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
keep <- seq(5, 85, 5)
p <- zgrid(x[-keep], y[-keep], z[-keep], gx, gx, "idw")
idx <- function(v) sapply(v, function(a) which.min(abs(gx - a)))
pred <- p$z[cbind(idx(y[keep]), idx(x[keep]))]
fig <- zplot(z[keep], pred, type = "scatter") |>
  zlabels(xlab = "Observed", ylab = "Predicted") |>
  zreference(slope = 1, linetype = 2)

zsave(fig, "e015.png", 124, 96, dpi = 225)
