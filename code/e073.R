# Three abundant species
# Normalise the selected species within each quadrat. Omit sites where none of the three species occurred.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
part <- ab[, i]
fig <- zternary(part[rowSums(part) > 0, ], normalise = TRUE)

zsave(fig, "e073.png", 168, 121, dpi = 165)
