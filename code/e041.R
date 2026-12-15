# Missing days in a rolling mean
# Require seven valid observations in every centred weekly window. Incomplete windows interrupt the line.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
w <- as.numeric(stats::filter(v, rep(1 / 7, 7)))
fig <- zplot(t, w, ylab = "Seven-day ozone (ppb)", type = "line")

zsave(fig, "e041.png", 168, 121, dpi = 165)
