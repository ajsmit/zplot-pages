# The seasonal distribution of peaks
# Assign dates above the empirical upper decile to monthly lanes. Check whether a cluster represents repeated high days.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
i <- which(v > quantile(v, .9, na.rm = TRUE))
lanes <- split(as.numeric(t[i] - t[1]), factor(month.abb[d$Month[i]], levels = month.abb[5:9]), drop = TRUE)
fig <- zeventplot(lanes, xlab = "Days since 1 May 1973")

zsave(fig, "e042.png", 168, 121, dpi = 165)
