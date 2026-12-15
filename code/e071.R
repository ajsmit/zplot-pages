# Community composition by management
# Calculate Bray–Curtis dissimilarities from the dune vegetation scores. Use the first two coordinates for a descriptive ordination.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
xy <- cmdscale(vegan::vegdist(ab), k = 2)
colnames(xy) <- c("Axis 1", "Axis 2")
fig <- zordination(xy, g, labels = rownames(dune))

zsave(fig, "e071.png", 168, 121, dpi = 165)
