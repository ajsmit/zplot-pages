# zplot version 2.1.0.9018
# Community composition by management
# Which of the dune meadow sites have similar plant communities? We calculate
# the Bray–Curtis dissimilarity between all the sites and display them along two
# axes. Sites that are close together have similar scores. See Lesson 12 for an
# explanation of the method.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
xy <- cmdscale(vegan::vegdist(ab), k = 2)
colnames(xy) <- c("Axis 1", "Axis 2")
fig <- zordination(xy, g, labels = rownames(dune))

zsave(fig, "e071.png", 124, 96, dpi = 225)
