# A shared legend with empty groups
# Retain a species colour when one panel lacks that species. Mark a third, entirely empty facet.
library(zplot)
d <- iris
d$site <- factor(ifelse(d$Species == "setosa", "Upper", "Lower"), levels = c("Upper", "Lower", "Absent"))
fig <- zfacet(d, "Sepal.Length", "Petal.Length", "site", group = "Species", ncol = 2)

zsave(fig, "e097.png", 168, 121, dpi = 165)
