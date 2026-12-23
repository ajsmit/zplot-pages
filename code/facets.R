# zplot version 2.1.0.9036
# Panels with an unused group
# Each group keeps its colour in every panel, also when a group has no data. The
# values are invented.

# Load the package
library(zplot)

# Two observations (the factor levels include a season and a group without data)
samples <- data.frame(
  season = factor(c("Wet", "Dry"), levels = c("Wet", "Dry", "Both")),
  group = factor(c("A", "B"), levels = c("A", "B", "C")),
  x = c(1, 2),
  y = c(2, 1)
)

# Draw one panel for each season and one colour for each group
fig <- zplot(
  samples,
  x = "x",
  y = "y",
  group = c("season", "group"), layout = "panels", inner = TRUE,
  colour = c(A = "#246792", B = "#CC6600", C = "#634B77")
)

# Save the figure (width and height in mm)
zsave(fig, "facets.png", width = 180, height = 142, dpi = 190)
