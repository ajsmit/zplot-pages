# zplot version 2.1.0.9017
# Diagnostics for an additive regression
# We add wind speed to the ozone model and examine the diagnostic plots. Look
# for a trend in the residuals, unequal variation, and single observations with
# a strong influence on the fit. A model should pass these checks before you
# interpret its coefficients.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
model <- lm(Ozone ~ Temp + Wind, data = d)
fig <- zdiagnostics(model)

zsave(fig, "e035.png", 133, 108, dpi = 210)
