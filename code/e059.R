# A gap in the velocity field
# Remove both components along a vertical strip. Streamlines should stop at the missing cells.
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x), label = "Simulated speed")
u[, 18:19] <- v[, 18:19] <- NA
p$z[, 18:19] <- NA
fig <- zstream(p, u, v, seeds = cbind(1:2, 0), colour = "white") |> zmissing()

zsave(fig, "e059.png", 168, 121, dpi = 165)
