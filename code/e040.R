# Grouping correlated variables
# Use complete observations so every pair has the same sample support. Preserve both axes when clustering a correlation matrix.
library(zplot)
a <- na.omit(airquality[1:4])
r <- cor(a)
fig <- zcluster(1 - r, symmetric = TRUE, label = "1 minus Pearson correlation")

zsave(fig, "e040.png", 168, 121, dpi = 165)
