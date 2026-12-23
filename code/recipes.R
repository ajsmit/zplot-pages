# zplot version 2.1.0.9035
# Four ways to summarise a sample
# How long are the petals of iris flowers? We calculate each summary ourselves,
# and then use zplot to draw the result.

# Load the package
library(zplot)

# Select the measurements (cm)
length_cm <- iris$Petal.Length
width_cm <- iris$Petal.Width

# ---- a. The density of points in two dimensions ----

# The grid on which we estimate the density
grid_length <- seq(-0.25, 8.25, length.out = 151)
grid_width <- seq(-0.55, 3.25, length.out = 101)

# A normal curve around each flower (the bandwidth sets the amount of smoothing)
curves <- function(grid, sample, bandwidth) {
  outer(grid, sample, dnorm, sd = bandwidth)
}

# Multiply the curves for width and length, and take the mean of all the flowers
density <- curves(grid_width, width_cm, 0.15) %*%
  t(curves(grid_length, length_cm, 0.3)) / length(length_cm)

# Draw the density in bands
a <- zplot(
  density,
  coords = list(y = grid_width, x = grid_length)
) |>
  zlabels(
    title = "Bivariate density",
    label = "Density (per square cm)",
    xlab = "Petal length (cm)",
    ylab = "Width (cm)"
  ) |>
  zbands(breaks = c(0.03, 0.08, 0.16, 0.32, 0.64))

# Add gridlines on top of the colours
a$grid <- TRUE

# ---- b. A histogram with a frequency polygon ----

# Count the flowers in bins of 0.25 cm
bins <- hist(length_cm, breaks = seq(0, 7, by = 0.25), plot = FALSE)

# Draw the counts as steps, and join the middle of each bin with a line
b <- zplot(
  bins$breaks, bins$counts,
  type = "step",
  colour = "#718D9D"
) |>
  zlabels(
    title = "Frequency polygon",
    xlab = "Petal length (cm)",
    ylab = "Number of flowers"
  ) |>
  zmark(bins$mids, bins$counts, "line", colour = "#BD452A", width_mm = 0.45)

# ---- c. Intervals for each species ----

# Start with empty axes
c <- zplot(
  c(0, 4), c(0.5, 7.25)
) |> zlabels(title = "Central 50%, 75% and 87.5%", ylab = "Petal length (cm)")
c$empty <- TRUE

# Name the three positions on the x axis
c <- zaxes(c, xticks = c(setosa = 1, versicolor = 2, virginica = 3))

# The lower limits of the three intervals, and the width of their boxes
lower <- c(0.0625, 0.125, 0.25)
half_width <- c(0.12, 0.21, 0.3)

# Draw the boxes and the median of each species
for (i in 1:3) {
  petals <- length_cm[iris$Species == levels(iris$Species)[i]]
  c <- c |>
    zmark(
      x = i - half_width, xend = i + half_width,
      y = quantile(petals, lower), yend = quantile(petals, 1 - lower),
      type = "rect",
      colour = "white", fill = c("#B4D9D3", "#60A99F", "#1D6B69")
    ) |>
    zmark(
      x = i - 0.28, xend = i + 0.28, y = median(petals),
      type = "segments",
      colour = "white", width_mm = 0.5
    )
}

# ---- d. One dot for each flower ----

# Round the lengths to the nearest 0.25 cm, and number the flowers in each bin
bin <- round(length_cm / 0.25) * 0.25
position <- ave(bin, bin, FUN = seq_along)

# Stack the dots
d <- zplot(
  bin, position,
  type = "scatter"
) |>
  zlabels(
    title = "Observations in 0.25 cm bins",
    xlab = "Petal length (cm)",
    ylab = "Position within bin"
  )

# ---- Combine the panels ----

fig <- zfigure(a, b, c, d, ncol = 2, font = 8)

# Save the figure (width and height in mm)
zsave(fig, "recipes.png", width = 185, height = 146, dpi = 180)
