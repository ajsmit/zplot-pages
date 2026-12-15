# Residual dependence on wind
# Plot departures from a temperature-only model against a different predictor. Use the horizontal line as a zero reference.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
fig <- zplot(d$Wind, resid(m), type = "scatter", xlab = "Wind (mph)", ylab = "Residual ozone (ppb)") |> zreference()

zsave(fig, "e033.png", 168, 121, dpi = 165)
