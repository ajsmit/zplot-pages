# Bandwidth and apparent modes
# Draw the same measurements with two explicit kernel widths. Look for peaks that disappear under heavier smoothing.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
f <- function(h) zdistribution(x, "density", bandwidth = h, title = paste(h, "cm"))
fig <- zfigure(f(.12), f(.55), ncol = 2)

zsave(fig, "e023.png", 168, 121, dpi = 165)
