# Difference between depths
# Check the selected depth coordinates before subtracting the deeper layer from the shallow layer. A positive difference indicates warmer surface water.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
slice <- function(i, k = 1) zplot(file, variable = "temperature", index = list(time = i, depth = k))
p <- slice(1, 1)
q <- slice(1, 10)
print(c(p$selection$depth, q$selection$depth))
fig <- zplot(p$z - q$z, coords = list(lat = p$y, lon = p$x), label = "Difference (K)")

zsave(fig, "e082.png", 168, 121, dpi = 165)
