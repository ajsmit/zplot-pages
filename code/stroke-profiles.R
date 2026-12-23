# zplot version 2.1.0.9035
# Compare physical stroke weights on a time series and a map.
library(zplot)

weights <- c("light", "standard", "heavy")
series <- zplot(as.numeric(time(lynx)), as.numeric(lynx),
  type = "line"
) |> zlabels(xlab = "Year", ylab = "Lynx pelts")
map <- zbasemap(
  projection = "mercator", extent = c(12, 30, -37, -26),
  coast = FALSE, graticule = FALSE
) |>
  zearth(layers = c("land", "coast", "borders")) |>
  zframe(interval = 2, label_interval = 4, grid = TRUE) |>
  zmark(15, -34, "arrows", 17.8, -32.5, colour = "#146F72") |>
  zmark(24, -35.7, "arrows", 20.5, -35, colour = "#146F72")
items <- lapply(weights, function(w) {
  series$title <- paste0(toupper(substr(w, 1, 1)), substring(w, 2))
  zfigure(series, map, strokes = w, font = 8)
})
page <- do.call(zlayout, c(items, list(ncol = 3)))
zsave(page, "stroke-profiles.png", width = 225, height = 116, dpi = 160)
