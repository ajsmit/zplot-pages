# Diagnostics for an additive regression
# Compare residual patterns and influential observations after including wind speed in the ozone model.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
model <- lm(Ozone ~ Temp + Wind, data = d)
fig <- zdiagnostics(model)

zsave(fig, "e035.png", 168, 121, dpi = 165)
