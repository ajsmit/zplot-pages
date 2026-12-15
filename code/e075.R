# Co-occurrence in a presence matrix
# Convert abundance scores to presence. Each matrix cell counts sites where both species occurred.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
p <- 1 * (ab[, i] > 0)
fig <- zplot(crossprod(p), label = "Shared sites", xlab = "Species index", ylab = "Species index")
print(colnames(p))

zsave(fig, "e075.png", 168, 121, dpi = 165)
