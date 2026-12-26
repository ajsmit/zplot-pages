# zplot version 2.1.0.9037
# Survey effort and non-detection
# Did we find no animals, or did we not look? This figure separates the two. A
# zero at a surveyed station is an observation, whereas a station with zero
# effort has no information at all. Dots mark counts of one, which we treat here
# as being below the limit of detection.
library(zplot)
set.seed(3)
a <- matrix(rpois(48, 2), 4, dimnames = list(LETTERS[1:4], NULL))
effort <- c(0, 2, 1, 2, 1, 2, 0, 1, 1, 1, 2, 1)
# Prepare rates in base R. Stations with zero effort remain unsampled.
rate <- sweep(unname(a), 2, replace(effort, effort == 0, NA_real_), "/")
low <- a == 1 & is.finite(rate)
# Draw the figure with zplot.
fig <- zplot(rate, aspect = "fill") |>
  zlabels(label = "Count per unit effort", xlab = "Station", ylab = "Species index") |>
  zstipple(unname(low), "Count of one", by_position = TRUE)

zsave(fig, "e077.png", 124, 96, dpi = 225)
