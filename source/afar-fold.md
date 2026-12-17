The gold route crosses model cells of [CRUST1.0](https://igppweb.ucsd.edu/~gabi/crust1.html). The lowermost interface marks the boundary between the crust and mantle. With `method = "contacts"`, `zslice()` assigns a unit by comparing the sampling height with each interface. A layer disappears wherever its upper and lower surfaces coincide.

Compare the inclined view with the distance plot. The regional model averages a degree of longitude and latitude per cell. Steps on the section reflect this resolution. The ETOPO surface can differ from the top of the crustal model. The curtain remains visible wherever the model rises above the terrain.

After drawing the sheet, use `range(cut$data$values, na.rm = TRUE)` to check the sampled unit numbers. Change the bearing in `zlandscape()` to inspect the back of the same section.
