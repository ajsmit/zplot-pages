# zplot version 2.1.0.9037
# Contributions to a pooled sample
# With pooled = TRUE, each curve ends at the share that the species contributes
# to the total weight. We give setosa twice the weight of the other two species.
# Can you work out where its curve should end before you look at the figure?
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
w <- ifelse(g == "setosa", 2, 1)
fig <- zdistribution(x, "empirical", weights = w, group = g, pooled = TRUE, xlab = "Petal length (cm)")

zsave(fig, "e022.png", 124, 96, dpi = 225)
