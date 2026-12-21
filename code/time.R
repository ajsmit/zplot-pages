# zplot version 2.1.0.9033
# Gaps in a time series of temperature
# What happens to a figure when some days are missing? We remove three days from
# a complete record, and delete the measurements of another day.

# Load the packages
library(zplot)
library(rzarr)

# Open the example data that come with rzarr
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

# Select one longitude (the 30th column is at 11.475°E)
section <- zplot(sst, index = list(lon = 30))

# Remove 11, 12 and 13 November
keep <- setdiff(1:30, 11:13)
temperature <- section$z[, keep]
days <- section$x[keep]

# Set the measurements of 22 November to missing
temperature[, days == as.Date("2019-11-22")] <- NA

# A function that draws the section with a choice of interpolation
draw_section <- function(method, title) {
  zplot(
    temperature,
    coords = list(lat = as.numeric(section$y), time = days),
    time_step = 1, # We expect one measurement per day
    interpolate = method,
    cmap = "thermal",
    limits = c(16, 28),
    missing = "#BAC6CD",
    contours = 20,
    contour_labels = TRUE
  ) |>
    zdeclare(units = "degC") |>
    zlabels(
      label = "Sea surface temperature (°C)",
      xlab = "November 2019",
      title = title
    )
}

# Draw the grid cells, and then a smooth display of the same values
native <- draw_section("native", "a    Native cells")
smooth <- draw_section("bilinear", "b    Bilinear display")

# Place the panels side by side with one colour scale
fig <- zfigure(
  native, smooth,
  ncol = 2,
  share = TRUE,
  title = "Sampling gaps in a daily temperature section",
  subtitle = "Angola–Benguela front at 11.475°E    /    November 2019",
  caption = "UK Met Office OSTIA with simulated gaps     /     White marks omitted dates (11–13 Nov)     /     Grey marks missing values (22 Nov)"
)

# Save the figure (width and height in mm)
zsave(fig, "time.png", width = 210, height = 127, dpi = 180)
