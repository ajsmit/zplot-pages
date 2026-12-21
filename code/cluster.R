# zplot version 2.1.0.9034
# Flowers grouped by their similarity
# Hierarchical clustering places similar flowers, and similar traits, next to
# each other.

# Load the package
library(zplot)

# Select every 20th flower and the four measurements
flowers <- iris[seq(1, 150, by = 20), 1:4]

# Give each trait a mean of zero and a standard deviation of one
flowers <- scale(flowers)

# Draw the clustered table
fig <- zcluster(
  flowers,
  cmap = "anomaly",
  limits = c(-2.5, 2.5)
) |> zlabels(label = "Standard deviations from the mean")

# Save the figure (width and height in mm)
zsave(fig, "cluster.png", width = 125, height = 108, dpi = 180)
