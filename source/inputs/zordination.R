# Prepare the data (base R)
fit <- prcomp(iris[1:4], scale. = TRUE)

# Draw the figure (zplot)
# Extend the arrows so all four variable names fit.
zordination(fit, iris$Species, variables = TRUE, multiplier = 8,
            title = "Iris measurements (arrow multiplier 8)")

# Prepare the data (base R)
cities <- cmdscale(eurodist, eig = TRUE)

# Draw the figure (zplot)
zordination(cities, labels = labels(eurodist))
