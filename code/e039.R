# zplot version 2.1.0.9002
# Pairwise relationships after centring
# Are the traits correlated within a species, or do we see a relationship only
# because the species differ? We subtract the mean of each species from its
# measurements. The relationships that remain are those among flowers of the
# same species.
library(zplot)
a <- as.data.frame(lapply(iris[1:3], function(v) v - ave(v, iris$Species)))
fig <- zpairs(a)

zsave(fig, "e039.png", 148, 138, dpi = 195)
