# A field survey of plant communities
library(zplot)

# Match sites to field records
data("dune", package = "vegan")
data("dune.env", package = "vegan")
stopifnot(identical(rownames(dune), rownames(dune.env)))
g <- dune.env$Management
total <- rowSums(dune)
print(table(g))

# Compare two summaries
D <- vegan::vegdist(dune, method = "bray")
xy <- cmdscale(D, k = 2)
colnames(xy) <- c("Coordinate 1", "Coordinate 2")
a <- zordination(xy, g, title = "Composition")
b <- zdistribution(total, "box", g, raw = TRUE, title = "Sum of scores")
fig <- zfigure(a, b, ncol = 2, font = 9)

zsave(fig, "t12.png", 176, 115, dpi = 180)

# Find the closest pair of sites by the original dissimilarities. How far apart are the same sites on the two displayed axes?
m <- as.matrix(D)
m[upper.tri(m, diag = TRUE)] <- Inf
pair <- which(m == min(m), arr.ind = TRUE)[1, ]
print(rownames(dune)[pair])
print(c(original = min(m), displayed = as.matrix(dist(xy))[pair[1], pair[2]]))
