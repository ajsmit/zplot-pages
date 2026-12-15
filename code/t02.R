# A survey is a sequence
library(zplot)

# Preserve the return journey
d <- data.frame(
  km = c(0, 2, 4, 6, 8, 6, 4, 2, 0),
  signal = c(4, 6, 8, 5, 3, 4, 6, 5, 3)
)
print(d[d$km == 4, ])

# Show both orderings
panel <- function(a, title) {
  zplot(a, "km", "signal",
    type = "line", title = title, xlab = "Distance (km)",
    ylab = "Fluorescence (relative units)"
  ) |>
    zmark(a$km, a$signal, "points", fill = "#B84D2F")
}
fig <- zfigure(panel(d, "Sampling order"), panel(d[order(d$km), ], "Sorted by distance"), ncol = 2, font = 9)

zsave(fig, "t02.png", 176, 115, dpi = 180)

# How far did the instrument travel along the transect? Compare total travel with its displacement between the first and last samples.
print(sum(abs(diff(d$km))))
print(tail(d$km, 1) - d$km[1])
