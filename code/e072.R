# Observed richness across sites
# Count species with positive scores in each quadrat. Overlay the site values on management-specific boxes.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
rich <- rowSums(ab > 0)
fig <- zdistribution(rich, "box", g, raw = TRUE, title = "Species per site")

zsave(fig, "e072.png", 168, 121, dpi = 165)
