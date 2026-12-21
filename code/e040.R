# zplot version 2.1.0.9034
# Grouping correlated variables
# We group the air quality variables by their Pearson correlations. A value of
# one minus the correlation is small when two variables increase together. Only
# days with complete records are included, so every correlation is based on the
# same days.
library(zplot)
a <- na.omit(airquality[1:4])
r <- cor(a)
fig <- zcluster(1 - r, symmetric = TRUE) |> zlabels(label = "1 minus Pearson correlation")

zsave(fig, "e040.png", 124, 96, dpi = 225)
