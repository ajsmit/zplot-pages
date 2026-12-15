# Comparing plant communities among sites
library(zplot)

# Match the sites in the two tables
# Load the species scores and the site descriptions
data("dune", package = "vegan")
data("dune.env", package = "vegan")
# Make sure that the sites are in the same order
stopifnot(identical(rownames(dune), rownames(dune.env)))
# Management type, and the sum of scores at each site
g <- dune.env$Management
total <- rowSums(dune)
print(table(g))

# Draw composition and abundance
# Dissimilarity between every pair of sites
D <- vegan::vegdist(dune, method = "bray")
# Place the sites on two axes
xy <- cmdscale(D, k = 2)
colnames(xy) <- c("Coordinate 1", "Coordinate 2")
# Composition beside the sum of scores
a <- zordination(xy, g, title = "Composition")
b <- zdistribution(total, "box", g, raw = TRUE, title = "Sum of scores")
fig <- zfigure(a, b, ncol = 2, font = 9)

zsave(fig, "t12.png", 176, 115, dpi = 180)

# Find the two sites with the smallest Bray–Curtis dissimilarity. How far apart
# are they on the two axes in the figure?
# Compare each pair only once
m <- as.matrix(D)
m[upper.tri(m, diag = TRUE)] <- Inf
# Find the most similar pair
pair <- which(m == min(m), arr.ind = TRUE)[1, ]
print(rownames(dune)[pair])
# Compare the original and displayed distances
print(c(original = min(m), displayed = as.matrix(dist(xy))[pair[1], pair[2]]))
