# zplot version 2.1.0.9038
# A gap in the velocity field
# What should a streamline do when it reaches an area without data? We remove
# both velocity components from a vertical strip. The streamlines stop at the
# gap, because we cannot know the direction of the flow inside it without
# measurements there.
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x)) |> zlabels(label = "Simulated speed")
u[, 18:19] <- v[, 18:19] <- NA
p$z[, 18:19] <- NA
fig <- zstream(p, u, v, seeds = cbind(1:2, 0), colour = "white") |> zmissing()

zsave(fig, "e059.png", 124, 96, dpi = 225)
