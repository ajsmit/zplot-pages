# zplot version 2.1.0.9033
# Preparing a figure for a paper
library(zplot)

# Define the comparison
# Open the example store
a <- rzarr::zarr_example(example = "ostia")
v <- rzarr::zarr_lazy(a, "sea_surface_temperature")
# Define the dates and the area once
dates <- as.Date(c("2019-11-05", "2019-11-25"))
area <- list(lon = c(10.5, 13.5), lat = c(-18.5, -15.5))

# Draw the figure at its final width
# Define one daily map
daily_map <- function(day) {
  zplot(v,
    at = c(area, list(time = day)), cmap = "thermal", limits = c(16, 28),
    contours = 20
  ) |>
    zlabels(label = "Sea surface temperature (°C)") |>
    zlabels(title = format(day, "%d %B")) |>
    zstipple(function(z) z >= 24, "At least 24 °C", spacing_mm = 2)
}
a1 <- daily_map(dates[1])
a2 <- daily_map(dates[2])

# Credit the data once
fig <- zfigure(a1, a2, ncol = 2, share = TRUE, font = 9) |>
  zlabels(
    title = "The Angola–Benguela front", subtitle = "November 2019",
    caption = "Contours mark 20 °C. Dots mark cells at or above 24 °C.",
    source = "Source: UK Met Office OSTIA"
  )

# Check the publication size
page <- zformat("A4", columns = 2, span = 2)
print(page)
report <- zsave(fig, "front.pdf", format = page, layout_report = TRUE)
print(report$issues)


zsave(fig, "t15.png", 176, 115, dpi = 180)

# Calculate the percentage of valid cells at 24 °C or warmer on each day. Does
# the answer change if you include only the cells with observations on both
# days?
# The two panels have the same grid
stopifnot(identical(a1$x, a2$x), identical(a1$y, a2$y))
# Percentage of all the valid cells on each day
100 * mean(a1$z >= 24, na.rm = TRUE)
100 * mean(a2$z >= 24, na.rm = TRUE)
# The cells with observations on both days
both <- !is.na(a1$z) & !is.na(a2$z)
# Percentage of the cells in common
100 * mean(a1$z[both] >= 24)
100 * mean(a2$z[both] >= 24)

# Will the symbols remain visible in print?
zstyles()
copy <- zstyle(fig, "Graphite")
ink <- zoutput(colour = "monochrome")
proof <- zproof(copy, page, output = ink)
zsave(proof, "proof.pdf")
zsave(proof, "lesson15-proof.png", dpi = 215)
