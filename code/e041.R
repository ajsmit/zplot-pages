# zplot version 2.1.0.9033
# Missing days in a rolling mean
# A seven-day running mean shows the changes over weeks more clearly than the
# daily values do. But what should we do about missing days? Here we require all
# seven observations, and the line has a gap wherever a window is incomplete.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
w <- as.numeric(stats::filter(v, rep(1 / 7, 7)))
fig <- zplot(t, w, type = "line") |> zlabels(ylab = "Seven-day ozone (ppb)")

zsave(fig, "e041.png", 124, 96, dpi = 225)
