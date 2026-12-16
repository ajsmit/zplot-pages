# USGS Open-File Report 97-470-A, https://doi.org/10.3133/ofr97470A
# Run beside the original GEO2_7G shapefile and africa-relief.tif.
library(terra)
g <- vect("GEO2_7G.SHP")
crs(g) <- "EPSG:4326"
groups <- list(
  "pCm", c("C","CD","Cm","D","DS","Du","O","OCm","Pz","S","SO"),
  c("P","PC","TrP","Tr","Trl"), c("J","JC","Jl","JTr","K","KC","KJ","Kl","Mz"),
  c("Mi","MiPi","Pi","Ti","Qv","Kimb"), c("Q","Qe","Qp","QT","T"),
  c("PzpC","MzPz","TK","S_d"), "H2O"
)
g$id <- rep(seq_along(groups), lengths(groups))[match(g$GLG, unlist(groups))]
g <- g[!is.na(g$id), ]
h <- rast("africa-relief.tif", guessCRS=FALSE)
if (!nzchar(crs(h))) crs(h) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
template <- crop(h,ext(-3600000,3600000,-4680000,4920000))
units <- project(g,crs(h))
rasterize(units, template, field="id", filename="rock-units.tif", overwrite=TRUE)
