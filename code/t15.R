# zplot version 2.1.0.9020
# Preparing a figure for a paper
library(zplot)

# Define the comparison
library(tidyverse)

# Open the example store
a <- rzarr::zarr_example(example = "ostia")
v <- rzarr::zarr_lazy(a, "sea_surface_temperature")
# Define the dates and the area once
dates <- as.Date(c("2019-11-05", "2019-11-25"))
area <- list(lon = c(10.5, 13.5), lat = c(-18.5, -15.5))

# Draw the figure at its final width
# The first date, with dots on the cells at 24 °C or warmer
a1 <- zplot(
  v,
  at = c(area, list(time = dates[1])),
  title = format(dates[1], "%d %B"),
  cmap = "thermal",
  limits = c(16, 28),
  contours = 20,
  label = "Sea surface temperature (°C)"
) |>
  zstipple(function(z) z >= 24, "At least 24 °C", spacing_mm = 2)
# The second date, drawn in the same way
a2 <- zplot(
  v,
  at = c(area, list(time = dates[2])),
  title = format(dates[2], "%d %B"),
  cmap = "thermal",
  limits = c(16, 28),
  contours = 20,
  label = "Sea surface temperature (°C)"
) |>
  zstipple(function(z) z >= 24, "At least 24 °C", spacing_mm = 2)
fig <- zfigure(a1, a2,
  strokes = "standard",
  ncol = 2, share = TRUE, title = "The Angola–Benguela front",
  caption = "UK Met Office OSTIA, November 2019. White contours mark 20 °C. Grey indicates missing cells.", font = 9
)
# Save at the final size, in millimetres
zsave(fig, "front.pdf", 180, 120, dpi = 350)

zsave(fig, "t15.png", 176, 115, dpi = 180)

# Calculate the percentage of valid cells at 24 °C or warmer on each day. Does
# the answer change if you include only the cells with observations on both
# days?
# The two panels have the same grid
stopifnot(identical(a1$x, a2$x), identical(a1$y, a2$y))
# One row per cell, for the cells with observations on both days
common <- tibble(first = as.vector(a1$z), last = as.vector(a2$z)) |>
  drop_na()
# Percentage of all the valid cells on each day
100 * mean(a1$z >= 24, na.rm = TRUE)
100 * mean(a2$z >= 24, na.rm = TRUE)
# Percentage of the cells in common
common |>
  summarise(across(everything(), \(x) 100 * mean(x >= 24)))
