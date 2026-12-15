# Joint spread within one species
# Remove between-species variation before comparing marginal distributions and the bivariate pattern.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
i <- g == "virginica"
fig <- zjoint(x[i], y[i], "Length (cm)", "Width (cm)")

zsave(fig, "e027.png", 168, 121, dpi = 165)
