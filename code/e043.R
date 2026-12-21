# zplot version 2.1.0.9034
# Monthly sample coverage
# Before we compare monthly means, we should know how many days they represent.
# These bars show the observed and missing days in each month from May to
# September 1973. Together they add up to the number of days in the month.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
n <- table(d$Month, factor(is.na(v), levels = c(FALSE, TRUE), labels = c("Observed", "Missing")))
fig <- zstack(5:9, unclass(n), xlab = "Month", ylab = "Days")

zsave(fig, "e043.png", 124, 96, dpi = 225)
