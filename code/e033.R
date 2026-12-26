# zplot version 2.1.0.9038
# Residual dependence on wind
# Temperature explains part of the variation in ozone. Is there anything left
# for wind to explain? We plot the residuals of the temperature model against
# wind speed. A pattern around the zero line suggests that wind belongs in the
# model.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
fig <- zplot(d$Wind, resid(m), type = "scatter") |>
  zlabels(xlab = "Wind (mph)", ylab = "Residual ozone (ppb)") |>
  zreference()

zsave(fig, "e033.png", 124, 96, dpi = 225)
