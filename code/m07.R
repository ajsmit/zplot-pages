# zplot version 2.1.0.9036
# Between two pressure levels
# How much colder is the air higher up in the atmosphere? We subtract the July
# temperature at 300 hPa from the temperature at 700 hPa. The distance between
# these two pressure levels varies, so the map shows the difference in °C
# between the levels and not the change per kilometre.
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
f <- fetch("air")
at_level <- function(h) zplot(f,variable="air",index=list(time=7),at=list(level=h))
a <- at_level(700)
b <- at_level(300)
stopifnot(identical(a$x,b$x),identical(a$y,b$y))
p <- zmap(a$z-b$z,coords=list(lat=a$y,lon=a$x),projection="equalearth",
  cmap="thermal",border=FALSE,
  interpolate="bilinear",graticule=FALSE,contours=seq(25,55,5),contour_colour="white") |>
  zlabels(label = "Temperature difference (°C)")
fig <- zfigure(p,title="Between two pressure levels",font=12,
  subtitle="07    /    July air temperature at 700 hPa minus 300 hPa     ·     1991–2020",
  caption="NOAA NCEP/NCAR Reanalysis 1. Contours every 5 °C. The lower level can intersect high terrain. Bilinear display, 2.5° grid. Coastlines from maps. Equal Earth projection.")

zsave(fig, "m07.png", 168, 133, dpi = 242)
zsave(fig, "m07.pdf", 168, 133, dpi = 600)
