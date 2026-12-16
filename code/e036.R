# zplot version 2.1.0.9005
# A log response
# Ozone concentrations are positive and their variation increases with the mean,
# so we fit the model to their logarithms. When we convert the fitted line back
# with exp(), we obtain the geometric mean, which is lower than the ordinary
# mean for data of this kind.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
u <- seq(min(x), max(x), length.out = 80)
q <- exp(predict(lm(log(y) ~ x), data.frame(x = u), interval = "confidence"))
fig <- zribbon(u, q[, 1], q[, 2], q[, 3], xlab = "Temperature (°C)", ylab = "Geometric mean ozone (ppb)")

zsave(fig, "e036.png", 124, 96, dpi = 225)
