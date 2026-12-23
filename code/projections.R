# zplot version 2.1.0.9035
# Coordinate labels on a Lambert conformal conic and a south polar map
library(zplot)

# Change these settings and rerun the script. Angles are in degrees, text size
# in points and offsets in mm (positive to the right and upwards).
label_format <- "compass"    # "compass" for 30°S or "signed" for -30°
label_size <- 7.5
tick_length <- 0.8           # degrees along the meridian or parallel
tick_width <- 0.16           # mm, or 0 to omit the short marks

# Southern Africa
region_step <- c(20, 10)     # longitude and latitude intervals in degrees
lon_y <- -55                 # latitude of the longitude labels
lon_angle <- 0               # counterclockwise from horizontal
lat_angle <- 0
lon_offset <- c(1, 0)
lat_offset <- c(1.6, -1.6)

# Southern Ocean
polar_step <- c(45, 10)
rim_style <- "tangent"       # "tangent", "horizontal" or "radial"
rim_gap <- 1.6               # mm outside the rim for tangent labels
ring_lon <- -160             # longitude of the latitude labels

# Set signed_example to TRUE to try all five changes together.
signed_example <- FALSE
if (signed_example) {
  label_format <- "signed"
  region_step <- c(10, 10)
  lon_y <- -54
  lon_angle <- 25
  rim_style <- "horizontal"
}

label_format <- match.arg(label_format, c("compass", "signed"))
rim_style <- match.arg(rim_style, c("tangent", "horizontal", "radial"))

# Use the same notation on both maps. Omit the suffix at 0° and 180°.
degree_label <- function(x, axis) {
  if (label_format == "signed") return(paste0(x, "°"))
  suffix <- if (axis == "lon") c("W", "E") else c("S", "N")
  direction <- ifelse(abs(x) %in% c(0, 180), "", suffix[1 + (x > 0)])
  paste0(abs(x), "°", direction)
}

# Select multiples of the interval inside each map.
ticks <- function(limits, step) {
  first <- floor(limits[1] / step) + 1
  last <- ceiling(limits[2] / step) - 1
  if (first > last) return(numeric())
  seq(first, last) * step
}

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
stopifnot(identical(rawToChar(readBin("ersst.nc", "raw", 3L)), "CDF"))

# Select January and choose the colours and contours
january <- zplot(
  "ersst.nc",
  variable = "sst",
  index = list(time = 1),
  cmap = "thermal",
  limits = c(-2, 28),
  interpolate = "bilinear",
  missing = "#E4E9EC",
  contours = c(5, 15, 25),
  contour_labels = TRUE,
  contour_colour = c("white", "#1A3B4C", "white")
) |> zlabels(label = "Sea surface temperature (°C)")

# Southern Africa. Draw the grid without automatic labels so we can choose
# the position, colour and angle of the text beside each tick.
region <- zmap(january, projection = "lambert", extent = c(-6, 54, -57, -15)) |>
  zcartography(interval = region_step, labels = "none")
region$title <- "a    Southern Africa"
lon <- ticks(region$lon, region_step[1])
lat <- ticks(region$lat, region_step[2])
south <- region$lat[1]
west <- region$lon[1]
if (length(lon)) {
  if (tick_width > 0) {
    region <- zmark(region, lon, south, "segments", yend = south + tick_length,
                    colour = "white", width_mm = tick_width)
  }
  region <- zmark(region, lon, lon_y, "text", text = degree_label(lon, "lon"),
                  size = label_size, colour = "white", just = "left",
                  angle = lon_angle, offset_mm = lon_offset)
}
if (length(lat)) {
  if (tick_width > 0) {
    region <- zmark(region, west, lat, "segments", xend = west + tick_length,
                    width_mm = tick_width)
  }
  region <- zmark(region, west, lat, "text", text = degree_label(lat, "lat"),
                  size = label_size, just = "left", angle = lat_angle,
                  offset_mm = lat_offset, colour = ifelse(lat <= -50, "white", "#153448"))
}

# Southern Ocean. The outer circle is at 39°S. Label the 180° meridian once.
polar <- zmap(january, projection = "south_polar", extent = c(-180, 180, -89, -39),
              central_longitude = 20) |>
  zcartography(interval = polar_step, labels = "none")
polar$title <- "b    Southern Ocean"
rim <- polar$lat[2]
lon <- ticks(c(-180, 180), polar_step[1])
if (180 %% polar_step[1] == 0) lon <- c(lon, 180)
if (tick_width > 0 && length(lon)) {
  polar <- zmark(polar, lon, rim, "segments", yend = rim - tick_length,
                 width_mm = tick_width)
}

# The central meridian points upwards. At this page size, move all labels
# inside if any meridian is within 20° of a horizontal or vertical axis.
tilt <- (lon - polar$central + 45) %% 90 - 45
outside <- rim_style == "tangent" && all(abs(tilt) >= 20)
# Turn each rim label with the meridian and keep the text right side up.
for (i in seq_along(lon)) {
  x <- lon[i]
  angle <- x - polar$central
  rotation <- switch(rim_style, tangent = -angle, horizontal = 0, radial = 90 - angle)
  rotation <- (rotation + 90) %% 180 - 90
  radial <- c(sinpi(angle / 180), cospi(angle / 180))
  if (outside) {
    offset <- rim_gap * radial
    # Slide labels near the panel edges along the tangent to avoid clipping.
    if (abs(tilt[i]) < 25) {
      offset <- offset + sign(tilt[i]) * 1.8 * c(radial[2], -radial[1])
    }
  } else {
    # Leave space for the full label inside the map.
    offset <- -(rim_gap + 4) * radial
  }
  polar <- zmark(polar, x, rim, "text", text = degree_label(x, "lon"),
                 size = label_size, angle = rotation, offset_mm = offset,
                 halo = if (!outside) "white")
}

# Place each latitude beside its circle. Use white lettering over cold water.
for (y in ticks(polar$lat, polar_step[2])) {
  polar <- zmark(polar, ring_lon, y, "text", text = degree_label(y, "lat"),
                 size = label_size, offset_mm = c(0, if (y == -80) 0 else 1.7),
                 colour = if (y >= -70 && y <= -60) "white" else "#153448",
                 halo = if (y == -80) "#E4E9EC")
}

# Place the panels side by side with one colour scale
fig <- zfigure(
  region, polar,
  ncol = 2,
  share = TRUE,
  title = "January sea surface temperature",
  subtitle = "1991–2020 climatology    /    Lambert conformal conic and south polar stereographic",
  caption = "NOAA ERSST v5     /     Bilinear display of the 2° grid     /     Grey indicates missing values"
)

# Save the figure (width and height in mm)
name <- if (signed_example) "projections-signed" else "projections"
zsave(fig, paste0(name, ".png"), width = 210, height = 155, dpi = 180)
