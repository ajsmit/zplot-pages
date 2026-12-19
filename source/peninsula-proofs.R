# Draw successive stages at matching bounds in the same R session as the sheet.
window <- function(panel) {
  zaxes(panel, x = c(256600, 265000), y = c(6237900, 6243350), fixed = TRUE) |>
    zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
}
zsave(window(relief), "cape-height.png", 186, 148, dpi = 205)
zsave(window(base_map), "cape-coast.png", 186, 148, dpi = 205)
zsave(window(transport), "cape-city.png", 186, 148, dpi = 205)
zsave(detail, "cape-plan.png", 148, 125, dpi = 205)
