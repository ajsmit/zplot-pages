# zplot version 2.1.0.9033
# A shared legend with empty groups
# If one panel has no setosa, the colours of the other species should not
# change. We keep all the species in the key and use the same colours
# everywhere. One of the three panels is empty, because we have no observations
# for that site.
library(zplot)
# Prepare the data (base R)
d <- iris
d$site <- factor(ifelse(d$Species == "setosa", "Upper", "Lower"), levels = c("Upper", "Lower", "Absent"))

# Draw the figure (zplot)
fig <- zplot(d, "Sepal.Length", "Petal.Length", group = c("site", "Species"), layout = "panels", inner = TRUE, ncol = 2)

zsave(fig, "e097.png", 134, 116, dpi = 210)
