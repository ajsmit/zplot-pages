# Ordination with group identity
# Standardise all four iris traits before principal component analysis. Retain the original ordering of the plants and check group labels.
library(zplot)
scores <- prcomp(iris[1:4], scale. = TRUE)$x
fig <- zordination(scores, iris$Species)
stopifnot(identical(fig$group, as.character(iris$Species)))

zsave(fig, "e038.png", 168, 121, dpi = 165)
