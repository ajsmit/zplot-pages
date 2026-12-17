# zplot version 2.1.0.9016
# Fiji at three levels of detail
# The islands are on both sides of 180° longitude. Three versions of the
# coastline show how much detail we lose with a small-scale source.

# Load the package
library(zplot)

# A function that draws one version (the files are downloaded the first time)
draw_fiji <- function(scale, sides = "bottom") {
  zbasemap(
    projection = "mercator",
    central_longitude = 180, # Keep the islands together
    extent = c(176, 182, -20, -15), # West, east, south and north
    coast = FALSE,
    graticule = FALSE,
    title = paste0("1:", scale, " million")
  ) |>
    zearth(
      scale = scale,
      layers = c("land", "coast"),
      download = TRUE,
      colours = c(ocean = "#E1F0F0", land = "#E1D1A4"),
      width_mm = c(coast = 0.15)
    ) |>
    zframe(
      interval = 1,
      label_interval = 2,
      style = "plain",
      grid = TRUE,
      sides = sides # The sides that have labels
    )
}

# Draw the three versions, with the least detail on the left
fig <- zfigure(
  draw_fiji(110, sides = c("bottom", "left")),
  draw_fiji(50),
  draw_fiji(10),
  ncol = 3,
  font = 8,
  title = "Fiji across the antimeridian",
  subtitle = "Three Natural Earth coastline scales    /    Mercator projection centred on 180°",
  caption = "All panels cover the same area. The labels above each panel give the scale of the source data."
)

# Save the figure (width and height in mm)
zsave(fig, "fiji.png", width = 184, height = 83, dpi = 240)
