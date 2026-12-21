# zplot version 2.1.0.9033
# The thermal gradient across the Southern Ocean
# Where does the sea surface temperature change most rapidly from north to
# south? For each cell we compare the temperatures 2° to the north and 2° to the
# south. High values mark the strongest contrasts. Strong fronts are often
# associated with strong currents, but we need more than temperature to
# calculate a current speed.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
fetch <- function(field) {
  ocean <- field == "sst"
  dataset <- if (ocean) "noaa.ersst.v5" else "ncep.reanalysis.derived/pressure"
  url <- sprintf("https://psl.noaa.gov/thredds/fileServer/Datasets/%s/%s.mon.ltm.1991-2020.nc", dataset, field)
  f <- file.path(cache, paste0(field, ".nc"))
  if (!file.exists(f)) download.file(url, f, mode = "wb")
  hash <- if (ocean) "b4f20ecfbf5e4c9276ff9e72adbf6205663e9efd64a3b1e74a0fcd2b3c72e99f" else
    "8fe6765d70e72bd99ff97dfb62c78cec69b274d3b0431f2dd8792b6bedd8496d"
  stopifnot(digest::digest(file = f, algo = "sha256") == hash)
  f
}
a <- zplot(fetch("sst"),variable="sst",index=list(time=1))
i <- 2:(nrow(a$z)-1)
dy <- abs(a$y[i+1]-a$y[i-1])*111.2
gradient <- 100*abs(a$z[i+1,]-a$z[i-1,])/dy
gradient[is.na(a$z[i,])] <- NA
p <- zmap(gradient,coords=list(lat=a$y[i],lon=a$x),projection="lambert",
  extent=c(-75,45,-65,-26),central_longitude=-15,standard_parallels=c(-35,-55),
  interpolate="bilinear",graticule=FALSE,cmap="Inferno",missing="#CDD6DF",coast=FALSE) |>
  zlabels(label = "Temperature contrast (°C per 100 km)") |>
  zearth(scale=50,layers=c("land","coast"),cache=cache,download=TRUE,key=FALSE)
fig <- zfigure(p,title="The thermal gradient across the Southern Ocean",font=12,
  subtitle="10    /    South Atlantic sector     ·     January     ·     1991–2020",
  caption="NOAA ERSST v5. Absolute difference across 4° of latitude, using 111.2 km per degree. Grey marks missing cells. Bilinear display. Natural Earth, 1:50 million. Lambert conformal conic projection.")

zsave(fig, "m10.png", 188, 142, dpi = 216)
zsave(fig, "m10.pdf", 188, 142, dpi = 600)
