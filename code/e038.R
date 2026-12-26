# zplot version 2.1.0.9038
# Ordination with group identity
# A principal component analysis combines the four iris measurements into new
# axes. We first standardise the variables, so that a trait with large numbers
# does not dominate the result. The code also checks that the species labels
# still match the flowers.
library(zplot)
scores <- prcomp(iris[1:4], scale. = TRUE)$x
fig <- zordination(scores, iris$Species)
stopifnot(identical(fig$group, as.character(iris$Species)))

zsave(fig, "e038.png", 124, 96, dpi = 225)
