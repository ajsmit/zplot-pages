# Pairwise relationships after centring
# Remove each species mean before comparing three plant traits. Centring separates variation within species from between-species differences.
library(zplot)
a <- as.data.frame(lapply(iris[1:3], function(v) v - ave(v, iris$Species)))
fig <- zpairs(a)

zsave(fig, "e039.png", 168, 121, dpi = 165)
