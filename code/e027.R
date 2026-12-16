# zplot version 2.1.0.9001
# Joint spread within one species
# Let us look at petal length and width in one species only. If we combined the
# three species, most of the relationship would come from the differences among
# species. The marginal histograms show the distribution of each variable
# separately.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
i <- g == "virginica"
fig <- zjoint(x[i], y[i], "Length (cm)", "Width (cm)")

zsave(fig, "e027.png", 124, 96, dpi = 225)
