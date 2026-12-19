# zplot version 2.1.0.9032
# The seasonal distribution of peaks
# On which days was ozone unusually high? We select the days above the 90th
# percentile and place them on one row per month. When several marks are close
# together, they may belong to a single episode lasting for days.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
i <- which(v > quantile(v, .9, na.rm = TRUE))
lanes <- split(as.numeric(t[i] - t[1]), factor(month.abb[d$Month[i]], levels = month.abb[5:9]), drop = TRUE)
fig <- zeventplot(lanes, xlab = "Days since 1 May 1973")

zsave(fig, "e042.png", 124, 96, dpi = 225)
