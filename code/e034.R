# zplot version 2.1.0.9003
# Comparing monthly fits
# Does the relationship between temperature and ozone change through the season?
# We fit a separate line for each month. The number of observations is in the
# title of each panel, so check it before you compare the widths of the
# confidence bands.
library(zplot)
d <- subset(airquality, complete.cases(Ozone, Temp, Wind))
x <- (d$Temp - 32) * 5 / 9
y <- d$Ozone
m <- lm(y ~ x)
panels <- lapply(split(seq_along(x), d$Month), function(i) zfit(x[i], y[i], title = paste(month.abb[d$Month[i[1]]], length(i))))
fig <- do.call(zfigure, c(panels, list(ncol = 3, font = 8)))

zsave(fig, "e034.png", 146, 108, dpi = 195)
