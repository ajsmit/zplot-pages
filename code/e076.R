# A similarity tree
# Convert a complete-linkage classification to a phylo object for display. Branches describe clustering of sites by community composition.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
hc <- hclust(vegan::vegdist(ab))
fig <- ztree(ape::as.phylo(hc), title = "Dune vegetation sites")

zsave(fig, "e076.png", 168, 121, dpi = 165)
