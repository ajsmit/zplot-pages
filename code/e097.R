# A shared legend with empty groups
# If one panel has no setosa, the colours of the other species should not
# change. We keep all the species in the key and use the same colours
# everywhere. One of the three panels is empty, because we have no observations
# for that site.
library(zplot)
d <- iris
d$site <- factor(ifelse(d$Species == "setosa", "Upper", "Lower"), levels = c("Upper", "Lower", "Absent"))
fig <- zfacet(d, "Sepal.Length", "Petal.Length", "site", group = "Species", ncol = 2)

zsave(fig, "e097.png", 168, 121, dpi = 165)
