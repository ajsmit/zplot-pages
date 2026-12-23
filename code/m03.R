# zplot version 2.1.0.9035
# Winter air over Antarctica
# Follow the labelled isotherms around the South Pole. They show the air
# temperature in July where the pressure is 500 hPa, which is several kilometres
# above sea level. The height of this pressure surface varies from place to
# place.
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
a <- zplot(fetch("air"), variable="air", at=list(level=500), index=list(time=7),
  limits=c(-52,-15), cmap="tide", interpolate="bilinear",
  contours=seq(-50,-15,5), contour_labels=TRUE, contour_colour="white") |>
  zlabels(label = "Air temperature (°C)")
p <- zmap(a,projection="south_polar",extent=c(-180,180,-90,-45),central_longitude=0,
          graticule=FALSE,border=FALSE)
fig <- zfigure(p, title="Winter air over Antarctica", font=12,
  subtitle="03    /    July at 500 hPa     ·     1991–2020",
  caption="NOAA NCEP/NCAR Reanalysis 1. Bilinear display of a 2.5° grid. Coastlines from maps. South polar stereographic projection.")

zsave(fig, "m03.png", 162, 132, dpi = 250)
zsave(fig, "m03.pdf", 162, 132, dpi = 600)
