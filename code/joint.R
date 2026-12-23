# zplot version 2.1.0.9035
# A scatterplot with marginal histograms
# The points show how petal length and width vary together. The histograms show
# the distribution of each measurement separately.

# Load the package
library(zplot)

# Draw the length against the width
fig <- zjoint(
  iris$Petal.Length, iris$Petal.Width,
  "Length (cm)", "Width (cm)"
)

# Save the figure (width and height in mm)
zsave(fig, "joint.png", width = 145, height = 145, dpi = 180)
