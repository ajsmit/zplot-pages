# zplot version 2.1.0.9033
# Uncertainty on both axes
# Both variables in a scatter plot can have measurement errors. For ten records
# we assume an error of 0.5 °C in temperature and 10% in ozone, and draw a bar
# in each direction. Notice that the ozone bars are longer at high
# concentrations.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
i <- seq_len(10)
a <- x[i]
b <- y[i]
fig <- zinterval(a, b, a - .5, a + .5, b * .9, b * 1.1, xlab = "Temperature (°C)", ylab = "Ozone (ppb)")

zsave(fig, "e037.png", 124, 96, dpi = 225)
