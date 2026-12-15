# Lightness and contour position
# Compare the same contour positions on coloured and monochrome backgrounds. Inspect whether the levels remain legible.
library(zplot)
p <- zplot(volcano, contours = seq(110, 180, 10), contour_labels = TRUE, label = "Elevation (m)")
fig <- zmosaic(zstyle(p, "scientific"), zstyle(p, "monochrome"), ncol = 2)

zsave(fig, "e099.png", 168, 121, dpi = 165)
