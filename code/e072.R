# zplot version 2.1.0.9036
# Observed richness across sites
# Species richness is the number of species present at a site, whatever their
# abundance. We count the species with a score above zero and group the sites by
# management type. The points show every site, since some of the groups have
# only a few.
library(zplot)
data("dune", package = "vegan")
data("dune.env", package = "vegan")
g <- dune.env$Management
ab <- as.matrix(dune)
i <- order(colSums(ab), decreasing = TRUE)[1:3]
rich <- rowSums(ab > 0)
fig <- zdistribution(rich, "box", g, raw = TRUE, title = "Species per site")

zsave(fig, "e072.png", 124, 96, dpi = 225)
