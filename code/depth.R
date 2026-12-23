# zplot version 2.1.0.9036
# Temperature and depth in two seasons
# How deep is the warm surface layer off southern Africa in January and in July?

# Load the package
library(zplot)

# Find the example data that come with rzarr
profiles <- rzarr::zarr_example_netcdf("profiles")

# A function that draws one month at 13.5°E (the second longitude in the file)
draw_month <- function(month, title) {
  zplot(
    profiles,
    variable = "temperature",
    index = list(lon = 2, time = month),
    cmap = "tide",
    contours = c(285, 288, 290)
  ) |> zlabels(label = "Potential temperature (K)", title = title)
}

# Draw January and July
january <- draw_month(1, "a    January 2020")
july <- draw_month(7, "b    July 2020")

# Place the panels side by side with one colour scale
fig <- zfigure(
  january, july,
  ncol = 2,
  share = TRUE,
  title = "The water column at 13.5°E",
  subtitle = "Monthly mean potential temperature off southern Africa",
  caption = "NOAA GODAS     /     White contours at 285, 288 and 290 K"
)

# Save the figure (width and height in mm)
zsave(fig, "depth.png", width = 210, height = 128, dpi = 180)
