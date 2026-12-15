# Quantiles with unequal weights
# Compare ordinary quartiles with a deliberately length-biased sample. Both panels group plants by species.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zfigure(zdistribution(x, "box", g, title = "Equal weights"), zdistribution(x, "box", g, weights = x^2, title = "Squared length weights"), ncol = 2, font = 8)

zsave(fig, "e024.png", 168, 121, dpi = 165)
