# zplot version 2.1.0.9034
# Difference between depths
# We subtract the temperature at 95 m from the temperature at 5 m. A positive
# difference means that the upper water is warmer. The code prints the two
# depths first, because we selected them by position and need to confirm that
# they are the ones we want.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
p <- slice(1, 1)
q <- slice(1, 10)
print(c(p$selection$depth, q$selection$depth))
fig <- zplot(p$z - q$z, coords = list(lat = p$y, lon = p$x)) |> zlabels(label = "Difference (K)")

zsave(fig, "e082.png", 124, 96, dpi = 225)
