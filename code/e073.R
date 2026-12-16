# zplot version 2.1.0.9007
# Three abundant species
# A ternary diagram shows three proportions that add up to one. We take the
# three species with the highest total scores and calculate their shares at each
# site. A site near a corner is dominated by one of the three. Every site has at
# least one of them, so no site is left out.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
part <- ab[, i]
fig <- zternary(part[rowSums(part) > 0, ], normalise = TRUE)

zsave(fig, "e073.png", 124, 96, dpi = 225)
