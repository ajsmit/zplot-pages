# zplot version 2.1.0.9035
# Temperature in bands of one degree
# Discrete bands make it easier to find the temperature on the colour scale. The
# front off Angola and Namibia is shown at the start and the end of November 2019.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

# A function that draws one day
draw_day <- function(day, title) {
  zplot(
    sst,
    at = list(time = day),
    cmap = "thermal",
    contours = c(19, 21, 23, 25),
    index_contours = c(21, 25), # Only the index contours have labels
    contour_labels = TRUE,
    contour_colour = c("white", "white", "#293D45", "white")
  ) |> zlabels(label = "Sea surface temperature (°C)", title = title) |>
    # One band for each degree from 18 to 26 °C
    zbands(breaks = 18:26)
}

# Draw the first and the last day of the month
first <- draw_day("2019-11-01", "a    1 November")
last <- draw_day("2019-11-30", "b    30 November")

# Place the panels side by side with one colour scale
fig <- zfigure(
  first, last,
  ncol = 2,
  share = TRUE,
  title = "The Angola–Benguela front in November 2019",
  subtitle = "Daily sea surface temperature    /    Index contours at 21 and 25 °C",
  caption = "UK Met Office OSTIA     /     Pointed ends indicate open intervals     /     Grey marks gaps in the contour surface"
)

# Save the figure (width and height in mm)
zsave(fig, "bands.png", width = 202, height = 138, dpi = 180)
