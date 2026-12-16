# zplot version 2.1.0.9013
# Violin and individual records
# A violin plot shows the shape of a distribution, but its smooth outline does
# not show the number of observations. We limit each density to the observed
# range for the species and add the individual measurements. Petal lengths were
# recorded to the nearest millimetre, and many flowers share the same value.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zdistribution(x, "violin", g, trim = TRUE, raw = TRUE, title = "Petal length by species (cm)")

zsave(fig, "e025.png", 124, 96, dpi = 225)
