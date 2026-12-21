# zplot version 2.1.0.9034
library(zplot)

# Simulated temperature on a two-degree grid. The section follows 9 degrees west.
lon <- seq(-179, 179, 2)
lat <- seq(-89, 89, 2)
depth <- seq(0, 2000, 20)
temperature <- function(shift) {
    outer(lat, lon, function(y, x)
        26 - 23 * sin((y - shift) * pi / 180)^2 + 2 * cos(x * pi / 90) * cos(y * pi / 180))
}
scale <- list(cmap = c("#26468C", "#18A88D", "#FFC657"), limits = c(0, 30))
surface <- function(shift, month) {
    zplot(temperature(shift), coords = list(lat = lat, lon = lon), scales = scale) |>
      zdeclare(units = "degC") |> zlabels(title = month, label = "Temperature (\u00b0C)")
}
jan <- surface(-8, "January")
jul <- surface(8, "July")
maps <- lapply(list(jan, jul), zmap, graticule = FALSE)

# Use the July temperatures along the meridian as the surface of the section.
water <- outer(depth, temperature(8)[, match(-9, lon)], function(z, t) 2 + (t - 2) * exp(-z/580))
section <- zplot(water, coords = list(depth = depth, lat = lat), x = "lat", y = "depth",
                 scales = scale, contours = c(5, 10, 15, 20), contour_colour = "white",
                 contour_labels = TRUE) |>
  zlabels(title = "July at 9\u00b0W",
          ylab = "Depth below the surface (m)",
          xlab = "Latitude along the meridian",
          label = "Temperature (\u00b0C)")

# Mark the meridian in red on a small inset.
locator <- zmark(zbasemap(graticule = FALSE), rep(-9, length(lat)), lat, "line", colour = "#CA382E")
locator <- zcompose(locator, function(p, dpi) {
    grid::grid.rect(gp = grid::gpar(fill = "white", col = NA))
    grid::pushViewport(grid::viewport(width = .92, height = .92))
    zdraw(p, dpi, bare = TRUE)
    grid::popViewport()
})
section <- zinset(section, locator, box = c(.035, .06, .27, .24))

# The maps share a colour bar. Align the section with the outer edges of the pair.
top <- zfigure(maps[[1]], maps[[2]], ncol = 2, share = TRUE, font = 10,
               title = "Seasonal surface temperature")
lower <- zfigure(section, font = 10, caption = "Simulated field on a two-degree grid")
fig <- zlayout(c("A", "B"), A = top, B = lower, align = TRUE, heights = c(40, 60))
zsave(fig, "aligned.png", 180, 210, dpi = 216)
