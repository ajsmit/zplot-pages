# zplot version 2.1.0.9034
# Co-occurrence in a presence matrix
# How often do two species occur at the same site? We change the scores to
# presence or absence, and then count the shared sites for every pair. The
# diagonal gives the number of sites for each species. Species that occur
# together do not necessarily interact.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
p <- 1 * (ab[, i] > 0)
fig <- zplot(crossprod(p)) |>
  zlabels(label = "Shared sites", xlab = "Species index", ylab = "Species index")
print(colnames(p))

zsave(fig, "e075.png", 124, 96, dpi = 225)
