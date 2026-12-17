# zplot version 2.1.0.9019
# Mean or individual response
# These two intervals answer different questions. The confidence interval
# describes our uncertainty about the mean ozone concentration at a given
# temperature. The prediction interval describes where a single new observation
# may fall, and it is always wider.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
f <- function(k) zfit(x, y, interval = k, title = k, xlab = "Temperature (°C)", ylab = "Ozone (ppb)")
fig <- zfigure(f("confidence"), f("prediction"), ncol = 2, font = 8)

zsave(fig, "e031.png", 124, 96, dpi = 225)
