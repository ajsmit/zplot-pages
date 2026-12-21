# zplot version 2.1.0.9033
# Six variables on the same coast
# Each panel has its own colour scale because the variables have different units.
# All the values are simulated.

# Load the package
library(zplot)

# Download the land, the coastline and the rivers (only the first time)
natural_earth <- zearth_data(
  scale = 10,
  layers = c("land", "coast", "rivers"),
  download = TRUE
)

# The grid off California
lat <- seq(35.025, 41.975, by = 0.05)
lon <- seq(-127.975, -120.025, by = 0.05)

# The latitude of every cell, and its distance from the coast in degrees
y <- outer(lat, lon, function(lat, lon) lat)
x <- outer(lat, lon, function(lat, lon) lon + 123 + 0.48 * (lat - 38))

# Simulate a plume of upwelled water along the coast, and some eddies
plume <- exp(-((x + 0.4 - 0.38 * sin(3 * y)) / 1.3)^2)
eddies <- cos(1.1 * x + y) * sin(1.8 * y - x)

# Calculate six variables
temperature <- 16 - 0.7 * (y - 38) - 4 * plume + eddies
chlorophyll <- 2.1 + 2 * eddies + 4 * plume
wind <- 9 + 2.5 * cos(x + 0.5 * y) + 3 * plume
current <- 0.16 + 0.11 * eddies + 0.28 * plume
mixed_layer <- 23 + 9 * sin(x / 2 + y) + 4 * eddies
salinity <- 33 + 0.55 * plume - 0.15 * eddies + 0.12 * (y - 38)

# A function that draws one variable
draw_map <- function(values, title, label, palette, sides = character()) {
  zmap(
    values,
    coords = list(lat = lat, lon = lon),
    projection = "mercator",
    extent = c(-128, -120, 35, 42), # West, east, south and north
    coast = FALSE,
    graticule = FALSE,
    key = "right",
    cmap = palette
  ) |>
    zlabels(label = label, title = title) |>
    zearth(
      natural_earth,
      colours = c(land = "#F2EFDA", coast = "#283739", rivers = "#77ACC6"),
      width_mm = c(coast = 0.14, rivers = 0.105),
      key = FALSE
    ) |>
    zframe(
      style = "plain",
      interval = 1,
      label_interval = c(2, 1), # Longitude and latitude
      grid = TRUE,
      sides = sides # The sides that have labels
    )
}

# Draw the six maps, with labels on the outer edges only
fig <- zfigure(
  draw_map(temperature, "(a)", "Temperature (°C)", "thermal", "left"),
  draw_map(chlorophyll, "(b)", "Chlorophyll (mg/m³)", "forest"),
  draw_map(wind, "(c)", "Wind speed (m/s)", "Viridis"),
  draw_map(current, "(d)", "Current speed (m/s)", "Plasma", c("bottom", "left")),
  draw_map(mixed_layer, "(e)", "Mixed layer (m)", "tide", "bottom"),
  draw_map(salinity, "(f)", "Salinity", "ag_GrnYl", "bottom"),
  ncol = 3,
  font = 7.5,
  title = "Coastal fields off California",
  subtitle = "Simulated values on a common 0.05° grid    /    Mercator projection",
  caption = "Natural Earth land and rivers, 1:10 million     /     Each panel has an independent colour scale."
)

# Save the figure (width and height in mm)
zsave(fig, "coast.png", width = 187, height = 139, dpi = 240)
