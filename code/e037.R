# Uncertainty on both axes
# Propagate an assumed thermometer tolerance separately from a relative ozone measurement error for ten records.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
i <- seq_len(10)
a <- x[i]
b <- y[i]
fig <- zinterval(a, b, a - .5, a + .5, b * .9, b * 1.1, xlab = "Temperature (°C)", ylab = "Ozone (ppb)")

zsave(fig, "e037.png", 168, 121, dpi = 165)
