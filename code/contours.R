# zplot version 2.1.0.9037
# Contours of a volcano
# The elevation of Maungawhau / Mount Eden in Auckland, from the volcano dataset
# that comes with R. Every fourth contour is an index contour.

# Load the package
library(zplot)

# Draw the elevations with contours every 5 m
relief <- zplot(
  volcano,
  cmap = c("#D2E3CF", "#FFF8DC", "#F6C78B"), # From low to high
  contours = seq(100, 190, by = 5),
  index_contours = seq(100, 180, by = 20), # Thicker lines every 20 m
  contour_colour = "#60361D"
) |> zlabels(label = "Elevation (m)", xlab = "Grid column", ylab = "Grid row")

# Add the titles
fig <- zfigure(
  relief,
  title = "Maungawhau / Mount Eden",
  subtitle = "Contours at 5 m intervals with index contours every 20 m",
  caption = "R datasets, volcano    /    Digitised by Ross Ihaka    /    Approximate elevations"
)

# Save the figure (width and height in mm)
zsave(fig, "contours.png", width = 145, height = 205, dpi = 180)
