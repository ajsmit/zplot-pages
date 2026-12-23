# zplot version 2.1.0.9035
# Quantiles with unequal weights
# What happens to a boxplot if longer petals are more likely to be sampled? The
# left panel gives every flower the same weight. In the right panel, the weight
# increases with the square of petal length, and we see how the quartiles of
# each species respond.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zfigure(zdistribution(x, "box", g, title = "Equal weights"), zdistribution(x, "box", g, weights = x^2, title = "Squared length weights"), ncol = 2, font = 8)

zsave(fig, "e024.png", 124, 96, dpi = 225)
