# zplot version 2.1.0.9038
# Trajectories in steady flow
# A streamline shows the path of a particle if the flow does not change through
# time. We start seven streamlines at increasing distances from the centre. In
# this rotating flow each one should form a circle, which is a useful test of
# the calculation.
library(zplot)
x <- seq(-3, 3, length.out = 35)
u <- -outer(x, rep(1, length(x)))
v <- -t(u)
p <- zplot(sqrt(u^2 + v^2), coords = list(y = x, x = x)) |> zlabels(label = "Simulated speed")
seed <- cbind(seq(.4, 2.8, .4), 0)
fig <- zstream(p, u, v, seeds = seed, steps = 160, colour = "white")

zsave(fig, "e058.png", 124, 96, dpi = 225)
