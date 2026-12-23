# zplot version 2.1.0.9036
# Intervals after transformation
# Here we show the petal lengths on their original scale and again after taking
# natural logarithms. The order of the flowers is unchanged, but the spacing
# between them is different, and so is the width of the central intervals.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zfigure(zdistribution(x, "halfeye", xlab = "Length (cm)"), zdistribution(log(x), "halfeye", xlab = "Log length in cm"), ncol = 2)

zsave(fig, "e026.png", 124, 96, dpi = 225)
