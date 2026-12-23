# zplot version 2.1.0.9035
# A curved temperature response
# A straight line does not always describe a response well. Here we fit a
# quadratic relationship between ozone and temperature, with its confidence
# interval. We draw the curve only over the observed temperatures, because the
# data cannot support a prediction outside this range.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
u <- seq(min(x), max(x), length.out = 100)
fit <- lm(y ~ poly(x, 2))
b <- predict(fit, data.frame(x = u), interval = "confidence")
fig <- zribbon(u, b[, 1], b[, 2], b[, 3], xlab = "Temperature (°C)", ylab = "Ozone (ppb)") |> zmark(x, y, "points", size_mm = 1)

zsave(fig, "e032.png", 124, 96, dpi = 225)
