# Mean or individual response
# Compare confidence and prediction intervals for ozone at a given temperature. Both calculations use the same linear fit.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
f <- function(k) zfit(x, y, interval = k, title = k, xlab = "Temperature (°C)", ylab = "Ozone (ppb)")
fig <- zfigure(f("confidence"), f("prediction"), ncol = 2, font = 8)

zsave(fig, "e031.png", 168, 121, dpi = 165)
