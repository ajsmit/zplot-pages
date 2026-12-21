# zplot version 2.1.0.9034
# Weighted samples by species
# An empirical cumulative curve shows the fraction of observations at or below
# each value. We weight each iris flower by its sepal width and draw one curve
# per species. Every curve ends at one, so we compare the shapes of the
# distributions and not the number of flowers.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zdistribution(x, "empirical", weights = iris$Sepal.Width, group = g, rug = TRUE, xlab = "Petal length (cm)")

zsave(fig, "e021.png", 124, 96, dpi = 225)
