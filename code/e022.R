# Contributions to a pooled sample
# Give one species twice the sampling weight and inspect the endpoints of the cumulative curves.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
w <- ifelse(g == "setosa", 2, 1)
fig <- zempirical(x, weights = w, group = g, pooled = TRUE, xlab = "Petal length (cm)")

zsave(fig, "e022.png", 168, 121, dpi = 165)
