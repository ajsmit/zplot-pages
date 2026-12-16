# zplot version 2.1.0.9007
# A similarity tree
# A cluster analysis joins the most similar sites first and continues until all
# of them are connected. The result is a tree. Its branches describe similarity
# in species composition, and have nothing to do with evolutionary
# relationships.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
hc <- hclust(vegan::vegdist(ab))
fig <- ztree(ape::as.phylo(hc), title = "Dune vegetation sites")

zsave(fig, "e076.png", 124, 96, dpi = 225)
