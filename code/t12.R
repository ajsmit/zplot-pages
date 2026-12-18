# zplot version 2.1.0.9020
# Comparing plant communities among sites
library(zplot)

# Match the sites in the two tables
# Prepare the data (base R)
# Load the species scores and the site descriptions
data("dune", package = "vegan")
data("dune.env", package = "vegan")
# Make sure that the sites are in the same order
stopifnot(identical(rownames(dune), rownames(dune.env)))
# Add the sum of scores at each site to the site descriptions
sites <- dune.env
sites$total <- rowSums(dune)
# Number of sites in each management type
table(sites$Management)

# Draw composition and abundance
# Prepare the data (base R)
# Dissimilarity between every pair of sites
D <- vegan::vegdist(dune, method = "bray")
# Place the sites on two axes
xy <- cmdscale(D, k = 2)
colnames(xy) <- c("Coordinate 1", "Coordinate 2")

# Draw the figure (zplot)
# Composition beside the sum of scores
a <- zordination(xy, sites$Management, title = "Composition")
b <- zdistribution(sites$total, "box", sites$Management, raw = TRUE, title = "Sum of scores")
fig <- zfigure(a, b, ncol = 2, font = 9)

zsave(fig, "t12.png", 176, 115, dpi = 180)

# Find the two sites with the smallest Bray–Curtis dissimilarity. How far apart
# are they on the two axes in the figure?
# One row for each pair of sites
pairs <- as.data.frame(as.table(as.matrix(D)), stringsAsFactors = FALSE)
names(pairs) <- c("site_1", "site_2", "dissimilarity")
# Every pair occurs twice, so keep one copy
pairs <- pairs[pairs$site_1 < pairs$site_2, ]
# Find the most similar pair
pairs[which.min(pairs$dissimilarity), ]
# Distance between the same two sites in the figure
as.matrix(dist(xy))["6", "7"]
