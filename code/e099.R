# zplot version 2.1.0.9035
# Lightness and contour position
# Compare the contour labels over a colour scale and its greyscale equivalent.
# Check the labels on the darkest and lightest parts of both panels. To convert
# the entire figure, pass output = zoutput(colour = "monochrome") to zsave().
library(zplot)
p <- zplot(volcano, contours = seq(110, 180, 10), contour_labels = TRUE) |>
  zlabels(label = "Elevation (m)")
rgb <- col2rgb(p$palette) / 255
shades <- grey(drop(c(.2126, .7152, .0722) %*% rgb))
fig <- zlayout(p, zscale(p, cmap = shades), ncol = 2)

zsave(fig, "e099.png", 124, 96, dpi = 225)
