# Weighted samples by species
# Give each plant a weight proportional to sepal width. Compare the weighted petal length distributions within species.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zempirical(x, weights = iris$Sepal.Width, group = g, rug = TRUE, xlab = "Petal length (cm)")

zsave(fig, "e021.png", 168, 121, dpi = 165)
