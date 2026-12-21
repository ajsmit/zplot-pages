# zplot version 2.1.0.9033
# Figures for irregular observations
# Four small examples with invented values. They show intervals with unequal
# arms, uneven sampling, missing values and the dates of events.

# Load the package
library(zplot)

# Points with a lower and an upper limit in both directions
x <- 1:5
y <- 1:5
a <- zinterval(
  x, y,
  xmin = c(0.7, 1, 2, 3.7, 4), xmax = x + 0.25,
  ymin = y - 0.4, ymax = y + 0.8,
  title = "Asymmetric intervals"
) |>
  # Add a curve, a diagonal line and a dashed vertical line
  zreference(fun = function(x) x + 0.2 * sin(3 * x), colour = "#BC4337") |>
  zreference(vertical = 3, linetype = 3)

# Steps of unequal width, with one missing value
b <- zplot(
  type = "step", data = c(0, 1, 2, 3, 5, 7, 8),
  y = c(2, 3, NA, 2, 1, 5)
) |> zlabels(title = "Irregular sampling")

# Two groups added together (the total is unknown if one value is missing)
groups <- cbind(
  A = 1:7,
  B = c(3, 4, 2, NA, 3, 4, 5)
)
c <- zstack(1:7, groups, title = "Cumulative totals")

# The dates on which two sites were sampled
d <- zeventplot(
  list(East = c(1, 3, 6), West = c(3, 4, 7)),
  title = "Sampling dates"
)

# Place the panels in two columns
fig <- zfigure(a, b, c, d, ncol = 2, font = 8)

# Save the figure (width and height in mm)
zsave(fig, "intervals.png", width = 186, height = 128, dpi = 180)
