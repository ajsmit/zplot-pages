# Intervals after transformation
# Compare central intervals for petal length and its natural logarithm. The relative width of a group changes with the scale.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zfigure(zhalfeye(x, xlab = "Length (cm)"), zhalfeye(log(x), xlab = "Log length in cm"), ncol = 2)

zsave(fig, "e026.png", 168, 121, dpi = 165)
