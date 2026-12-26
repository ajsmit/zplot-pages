# zplot version 2.1.0.9038
# January sea surface temperature
# A map of the whole ocean, drawn from a NetCDF file that we download from NOAA.

# Load the package
library(zplot)

# Reuse the atlas data when the local copy matches the published checksum.
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
candidate <- file.path(cache, "sst.nc")
sha <- "b4f20ecfbf5e4c9276ff9e72adbf6205663e9efd64a3b1e74a0fcd2b3c72e99f"
if (!file.exists("ersst.nc") && file.exists(candidate) &&
  requireNamespace("digest", quietly = TRUE) &&
  digest::digest(file = candidate, algo = "sha256") == sha) {
  file.copy(candidate, "ersst.nc")
}
if (!file.exists("ersst.nc")) {
  download.file(
    "https://psl.noaa.gov/thredds/fileServer/Datasets/noaa.ersst.v5/sst.mon.ltm.1991-2020.nc",
    destfile = "ersst.nc", mode = "wb"
  )
}

# Draw the map for the first month, which is January
world <- zmap(
  "ersst.nc",
  variable = "sst",
  index = list(time = 1),
  projection = "equalearth", # Areas are in the correct proportion
  cmap = "thermal",
  limits = c(-2, 32)
) |> zlabels(label = "Sea surface temperature (°C)")

# Add the titles
fig <- zfigure(
  world,
  title = "January sea surface temperature",
  subtitle = "Monthly mean for 1991–2020",
  caption = "NOAA ERSST v5     /     Equal Earth projection     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
zsave(fig, "earth.png", width = 190, height = 138, dpi = 180)
