# zplot version 2.1.0.9036
# The reach of tropical surface water
# For how many months of the year is the sea surface at 28 °C or warmer? We
# count the months in each cell, using the mean conditions for 1991–2020. A cell
# must have data for all 12 months. Otherwise, missing months would make the
# warm season look shorter than it is.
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
f <- fetch("sst")
months <- lapply(1:12, function(i) zplot(f,variable="sst",index=list(time=i)))
a <- months[[1]]
n <- Reduce("+",lapply(months,function(x) x$z >= 28))
p <- zmap(n,coords=list(lat=a$y,lon=a$x),projection="mercator",extent=c(25,158,-26,30),
  central_longitude=90,coast=FALSE,graticule=FALSE,cmap="Viridis",limits=c(0,12)) |>
  zlabels(label = "Months at or above 28 °C") |>
  zearth(scale=50,layers=c("land","coast"),cache=cache,download=TRUE,key=FALSE) |>
  zframe(interval=5,label_interval=20,width_mm=1)
fig <- zfigure(p,title="The reach of tropical surface water",font=12,
  subtitle="06    /    Indian Ocean and western Pacific     ·     1991–2020",
  caption="NOAA ERSST v5. Counts from twelve monthly climatologies on the native 2° grid. Grey indicates incomplete coverage. Natural Earth, 1:50 million. Mercator projection.")

zsave(fig, "m06.png", 168, 133, dpi = 242)
zsave(fig, "m06.pdf", 168, 133, dpi = 600)
