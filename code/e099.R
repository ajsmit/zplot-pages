# zplot version 2.1.0.9017
# Lightness and contour position
# Will your figure still work if somebody prints it in black and white? We draw
# the same contours over a coloured and a monochrome background. Check that you
# can read the labels on the darkest and lightest parts of both panels.
library(zplot)
p <- zplot(volcano, contours = seq(110, 180, 10), contour_labels = TRUE, label = "Elevation (m)")
fig <- zmosaic(zstyle(p, "scientific"), zstyle(p, "monochrome"), ncol = 2)

zsave(fig, "e099.png", 124, 96, dpi = 225)
