# zplot version 2.1.0.9038
# Four summaries of iris petals
# How do the lengths and widths of petals vary within and among three species?

# Load the package
library(zplot)

# The cumulative distribution of petal length in each species
a <- zdistribution(
  iris$Petal.Length, "empirical",
  group = iris$Species,
  rug = TRUE, # A short line for each flower
  xlab = "Petal length (cm)"
)

# A linear model of petal width against petal length
b <- zfit(
  iris$Petal.Length, iris$Petal.Width,
  title = "Fitted mean and 95% confidence band",
  xlab = "Petal length (cm)",
  ylab = "Petal width (cm)"
)

# The median and the central intervals of petal length
c <- zdistribution(
  iris$Petal.Length, "halfeye",
  title = "Median and central intervals",
  xlab = "Petal length (cm)"
)

# The mean sepal width in bins of petal length and petal width
d <- zreduce(
  iris$Petal.Length, iris$Petal.Width, iris$Sepal.Width,
  seq(0, 7, by = 0.5), seq(0, 2.6, by = 0.2), # The edges of the bins
  missing = "white"
) |>
  zlabels(
    label = "Mean sepal width (cm)",
    xlab = "Petal length (cm)",
    ylab = "Petal width (cm)"
  )

# Add gridlines on top of the colours
d$grid <- TRUE

# Arrange the panels (each letter shows the space that a panel fills)
fig <- zlayout(
  c(
    "AAB",
    "CCD"
  ),
  A = a, B = b, C = c, D = d,
  widths = c(1, 1, 2)
)

# Save the figure (width and height in mm)
zsave(fig, "distributions.png", width = 198, height = 142, dpi = 180)
