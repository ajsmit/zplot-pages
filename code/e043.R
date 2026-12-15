# Monthly sample coverage
# Separate valid observations from missing days using additive counts. Compare with the calendar length of each month.
library(zplot)
d <- airquality
t <- as.Date("1973-05-01") + seq_len(nrow(d)) - 1
v <- d$Ozone
n <- table(d$Month, factor(is.na(v), levels = c(FALSE, TRUE), labels = c("Observed", "Missing")))
fig <- zstack(5:9, unclass(n), xlab = "Month", ylab = "Days")

zsave(fig, "e043.png", 168, 121, dpi = 165)
