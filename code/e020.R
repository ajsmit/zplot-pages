# Survey tracks with gaps
# An explicit missing position breaks the survey path. Points preserve the sampling stations on either side of the gap.
library(zplot)
set.seed(207)
x <- runif(85)
y <- runif(85)
z <- sin(5 * x) + cos(4 * y) + rnorm(85, 0, .12)
gx <- seq(0, 1, length.out = 60)
i <- order(x)
z[i[35:42]] <- NA
fig <- zplot(x[i], z[i], type = "line", xlab = "Position", ylab = "Simulated response") |> zmark(x[i], z[i], "points", size = 1)

zsave(fig, "e020.png", 168, 121, dpi = 165)
