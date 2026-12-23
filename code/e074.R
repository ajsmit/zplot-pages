# zplot version 2.1.0.9036
# Species in management order
# It is easier to compare management types when their sites are next to each
# other. We sort the sites by management and draw the scores of three species.
# The code prints the sorting index, which you need to trace a column back to
# its original site.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
j <- order(g)
mat <- t(ab[j, i])
colnames(mat) <- NULL
fig <- zplot(unname(mat), aspect = "fill") |>
  zlabels(label = "Score", xlab = "Site in management order", ylab = "Species index")
print(j)

zsave(fig, "e074.png", 124, 96, dpi = 225)
