# zplot version 2.1.0.9034
# Historical survey H09459 (1974). For research and illustration only.
library(zplot)
library(sf)

file <- "H09459.a93.gz"
if (!file.exists(file)) {
  file <- tempfile(fileext = ".gz")
  download.file("https://data.ngdc.noaa.gov/platforms/ocean/nos/coast/H08001-H10000/H09459/GEODAS/H09459.a93.gz", file, mode = "wb")
}
stopifnot(digest::digest(file = file, algo = "sha256") ==
  "0ae9e9eca08b1512cb6263283d3b9e42dbbd07a956d14e57c3b4d4dac207d14a")
read_survey <- function(file) {
  con <- gzfile(file)
  on.exit(close(con))
  z <- readLines(con)
  d <- data.frame(
    id = seq_along(z), lon = as.numeric(substr(z, 18, 27)) / 1e6,
    lat = as.numeric(substr(z, 9, 17)) / 1e6, depth = as.numeric(substr(z, 28, 33)) / 10
  )
  d[substr(z, 34, 37) == "0711", ]
}
d <- read_survey(file)
xy <- st_coordinates(st_transform(st_as_sf(d, coords = c("lon", "lat"), crs = 4269), 26917))
d$x <- round(xy[, 1], 2)
d$y <- round(xy[, 2], 2)
d <- subset(d, x >= 513000 & x <= 516000 & y >= 3543600 & y <= 3545700)
stopifnot(nrow(d) == 2035)

sea <- colorRampPalette(c("#F6E7C4", "#C0E2DA", "#71C0C5", "#388CA7", "#15517A"))
map <- zgrid(d$x, d$y, d$depth, seq(513010, 515990, 20), seq(3543610, 3545690, 20),
  method = "idw", radius = 112, duplicate = "mean", power = 1.5, cmap = sea(128), limits = c(0, 14), aspect = "equal", contours = c(2, 5, 8, 11),
  contour_colour = "#17587994", contour_width_mm = 0.04762, interpolate = "bilinear"
) |>
  zdeclare(units = "m") |>
  zlabels(
    xlab = "Easting (m)",
    ylab = "Northing (m)",
    title = "Tybee Roads   /   1974",
    label = "Depth below mean low water (m)"
  ) |>
  zdeclare(crs = 26917) |>
  zsoundings(d$x, d$y, d$depth, "Mean low water", id = d$id, size = 7, spacing_mm = 11)

plan <- zenlarge(map, 210, 345)
print(plan$candidates)
pair <- zenlarge(map, x = c(514700, 515660), y = c(3544310, 3544980), approve = TRUE)
proof <- zsave(pair, "tybee.pdf", 210, 345, layout_report = TRUE)
write.csv(proof$soundings, "tybee.csv", row.names = FALSE)
print(with(proof$soundings, table(panel, reason)))
zsave(pair, "tybee.png", 210, 345, dpi = 165)
