# zplot version 2.1.0.9038
# Plant communities in dune meadows
# Do meadows under different management have different plants? The dune dataset
# has 20 sites and 30 species.

# Load the packages
library(vegan)
library(zplot)

# Load the species scores and the site descriptions
data(dune)
data(dune.env)

# Calculate the Bray–Curtis dissimilarity between every pair of sites, and place
# the sites on two axes
sites <- cmdscale(vegdist(dune, method = "bray"), k = 2)
colnames(sites) <- c("Coordinate 1", "Coordinate 2")
a <- zordination(sites, dune.env$Management, title = "a    Bray-Curtis distances")

# The sum of scores at each site, for each type of management
b <- zdistribution(
  rowSums(dune), "box", dune.env$Management,
  raw = TRUE, # Show the sites on top of the boxes
  title = "b    Total abundance score"
)

# Find the three species with the highest total score
totals <- sort(colSums(dune), decreasing = TRUE)
common <- dune[names(totals)[1:3]]

# The proportions of the three species at each site
c <- zternary(common, normalise = TRUE, title = "c    Relative abundance")

# The same three species at the first nine sites
d <- zplot(unname(t(common[1:9, ])), aspect = "fill") |>
  zlabels(
    label = "Score",
    xlab = "Site",
    ylab = "Species",
    title = "d    Selected sites"
  )
d$xlab <- "Site"
d$ylab <- ""

# Place the panels in two columns
fig <- zfigure(
  a, b, c, d,
  ncol = 2,
  font = 9,
  title = "Plant communities in Dutch dune meadows",
  subtitle = "Management groups and three common taxa",
  caption = "Source: vegan dune and dune.env. Site scores use principal coordinates. The ternary plot uses within-site proportions."
)

# Save the figure (width and height in mm)
zsave(fig, "dunes.png", width = 185, height = 182, dpi = 190)
