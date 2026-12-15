# Residuals at withheld stations
# Withhold every fifth station. Compare predictions from the closest grid cell with its observed value against the identity line.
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
fig <- zplot(z[keep], pred, type = "scatter", xlab = "Observed", ylab = "Predicted") |> zreference(slope = 1, lty = 2)

zsave(fig, "e015.png", 168, 121, dpi = 165)
