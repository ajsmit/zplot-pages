# Requires zplot 2.1.0.9029 or later
# Survey tracks with gaps
# If a station has no measurement, the line should stop there. We set eight
# consecutive responses to missing, and zplot breaks the line at the gap. The
# points show you which stations were observed on either side.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
i <- order(x)
z[i[35:42]] <- NA
fig <- zplot(x[i], z[i], type = "line") |>
  zlabels(xlab = "Position", ylab = "Simulated response") |>
  zmark(size_mm = 1)

zsave(fig, "e020.png", 124, 96, dpi = 225)
