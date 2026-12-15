# The order of observations along a transect
library(zplot)

# Keep the return journey in the table
# Simulated observations in sampling order
d <- data.frame(
  km = c(0, 2, 4, 6, 8, 6, 4, 2, 0),
  signal = c(4, 6, 8, 5, 3, 4, 6, 5, 3)
)
# Show the two records at 4 km
print(d[d$km == 4, ])

# Compare the two orderings
# A function that draws one panel
panel <- function(a, title) {
  zplot(a, "km", "signal",
    type = "line", title = title, xlab = "Distance (km)",
    ylab = "Fluorescence (relative units)"
  ) |>
    zmark(a$km, a$signal, "points", fill = "#B84D2F")
}
# Draw the original table beside the sorted copy
fig <- zfigure(panel(d, "Sampling order"), panel(d[order(d$km), ], "Sorted by distance"), ncol = 2, font = 9)

zsave(fig, "t02.png", 176, 115, dpi = 180)

# How far did the instrument travel along the transect? Compare the total
# distance travelled with the displacement between the first and last samples.
# Total distance travelled
print(sum(abs(diff(d$km))))
# Displacement between the first and last samples
print(tail(d$km, 1) - d$km[1])
