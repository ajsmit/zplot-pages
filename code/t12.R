# zplot version 2.1.0.9007
# Comparing plant communities among sites
library(zplot)

# Match the sites in the two tables
library(tidyverse)

# Load the species scores and the site descriptions
data("dune", package = "vegan")
data("dune.env", package = "vegan")
# Make sure that the sites are in the same order
stopifnot(identical(rownames(dune), rownames(dune.env)))
# Add the sum of scores at each site to the site descriptions
sites <- dune.env |>
  mutate(total = rowSums(dune))
# Number of sites in each management type
count(sites, Management)

# Draw composition and abundance
# Dissimilarity between every pair of sites
D <- vegan::vegdist(dune, method = "bray")
# Place the sites on two axes
xy <- cmdscale(D, k = 2)
colnames(xy) <- c("Coordinate 1", "Coordinate 2")
# Composition beside the sum of scores
a <- zordination(xy, sites$Management, title = "Composition")
b <- zdistribution(sites$total, "box", sites$Management, raw = TRUE, title = "Sum of scores")
fig <- zfigure(a, b, ncol = 2, font = 9)

zsave(fig, "t12.png", 176, 115, dpi = 180)

# Find the two sites with the smallest Bray–Curtis dissimilarity. How far apart
# are they on the two axes in the figure?
# One row for each pair of sites
pairs <- as.matrix(D) |>
  as_tibble(rownames = "site_1") |>
  pivot_longer(-site_1, names_to = "site_2", values_to = "dissimilarity") |>
  filter(site_1 < site_2)
# Find the most similar pair
slice_min(pairs, dissimilarity)
# Distance between the same two sites in the figure
as.matrix(dist(xy))["6", "7"]
