# zplot version 2.1.0.9036
# Where does the water column cool most rapidly?
library(zplot)

# Prepare a section in base R
depth <- c(0, 5, 10, 20, 40, 80)
lon <- 14:18
temperature <- outer(depth, lon, function(d, x) {
  10 + 8 * exp(-d / (15 + 5 * (x - 14)))
})
temperature[, 3]

# Compare a section with one profile
# Describe the vertical coordinate
axes <- list(depth = zcoord(depth, "m", "depth"), lon = lon)
section <- zplot(temperature, coords = axes, cmap = "thermal") |>
  zdeclare(units = "degC") |>
  zlabels(label = "Temperature")
print(section)

# Select the third station
profile <- zplot(temperature,
  coords = axes, at = list(lon = 16),
  type = "line"
) |>
  zdeclare(units = "degC") |>
  zlabels(title = "16°E", xlab = "Temperature", ylab = "Depth (m)") |>
  zmark(size_mm = 2)
print(profile)

# Mark the station in the section
marked <- zmark(section, c(16, 16), range(depth), "line", colour = "white")
fig <- zfigure(marked, profile, ncol = 2, font = 9)


zsave(fig, "t12.png", 176, 115, dpi = 180)

# At 16°E, which sampled interval shows the greatest cooling per metre? Check
# the profile against the source column before calculating the rates.
observed <- temperature[, match(16, lon)]
stopifnot(identical(as.numeric(profile$x), as.numeric(observed)))
cooling <- -diff(observed) / diff(depth)
i <- which.max(cooling)
print(c(top = depth[i], bottom = depth[i + 1], degrees_per_metre = cooling[i]))

# Is the temperature gradient constant?
at_station <- temperature[, 3]
fit <- zfit(depth, at_station) |>
  zlabels(xlab = "Depth (m)", ylab = "Temperature (°C)")
coef(fit$model)
zsave(fit, "lesson12-gradient.png", 154, 101, dpi = 215)
