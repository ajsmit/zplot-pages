# zplot version 2.1.0.9020
# Bandwidth and apparent modes
# A density curve depends on the bandwidth that we choose. A narrow bandwidth
# shows many small peaks, which a wide one joins into fewer, broader peaks. If a
# peak disappears after a small change in the bandwidth, be careful about giving
# it a biological meaning.
library(zplot)
x <- iris$Petal.Length
y <- iris$Petal.Width
g <- iris$Species
f <- function(h) zdistribution(x, "density", bandwidth = h, title = paste(h, "cm"))
fig <- zfigure(f(.12), f(.55), ncol = 2)

zsave(fig, "e023.png", 124, 96, dpi = 225)
