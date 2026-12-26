# zplot version 2.1.0.9037
# Points and lines from data frames
# zplot() also draws tables. Here we use two datasets that come with R.

# Load the packages
library(zplot)

# Prepare the data (base R)
# Combine the month and the day into a date
ozone <- airquality
ozone$date <- as.Date(ISOdate(1973, ozone$Month, ozone$Day))

# Draw the figure (zplot)
# A scatterplot with one colour for each species
flowers <- zplot(
  iris,
  x = "Sepal.Length",
  y = "Petal.Length",
  group = "Species"
) |>
  zlabels(
    title = "a    Iris morphology",
    xlab = "Sepal length (cm)",
    ylab = "Petal length (cm)"
  )

# A time series (the line is interrupted where measurements are missing)
air <- zplot(
  ozone,
  x = "date",
  y = "Ozone",
  type = "line",
  colour = "#116D76"
) |> zlabels(title = "b    New York, 1973", xlab = "Sampling date", ylab = "Ozone (ppb)")

# Place the panels side by side
fig <- zfigure(
  flowers, air,
  ncol = 2,
  caption = "R datasets     /     Anderson's iris measurements and New York air quality records"
)

# Save the figure (width and height in mm)
zsave(fig, "observations.png", width = 210, height = 100, dpi = 180)
