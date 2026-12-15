# Comparing monthly fits
# Fit separate temperature relationships for each calendar month. Check sample sizes before comparing confidence bands.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
panels <- lapply(split(seq_along(x), d$Month), function(i) zfit(x[i], y[i], title = paste(month.abb[d$Month[i[1]]], length(i))))
fig <- do.call(zfigure, c(panels, list(ncol = 3, font = 8)))

zsave(fig, "e034.png", 168, 121, dpi = 165)
