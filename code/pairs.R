# zplot version 2.1.0.9013
# Every pair of three measurements
# Which measurements of iris flowers are correlated? One figure compares them all.

# Load the package
library(zplot)

# Select three columns and draw every pair
fig <- zpairs(iris[c("Sepal.Length", "Sepal.Width", "Petal.Length")])

# Save the figure (width and height in mm)
zsave(fig, "pairs.png", width = 180, height = 180, dpi = 180)
