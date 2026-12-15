# Species in management order
# Arrange quadrats by management before plotting abundance scores. The sorting index recovers the original site numbers.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
j <- order(g)
mat <- t(ab[j, i])
colnames(mat) <- NULL
fig <- zabundance(mat)
print(j)

zsave(fig, "e074.png", 168, 121, dpi = 165)
