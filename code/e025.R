# Violin and individual records
# Show the measurements alongside a smoothed distribution. Check which groups have repeated measurements.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
fig <- zdistribution(x, "violin", g, raw = TRUE, title = "Petal length by species (cm)")

zsave(fig, "e025.png", 168, 121, dpi = 165)
