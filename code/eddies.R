dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run after eddy_tracks.py. Supply the folder containing both gzip CSV files.
library(zplot)
library(sf)
# Optional local cache supplied as the first script argument.
args <- commandArgs(TRUE)
cache <- if (length(args)) args[1] else tempdir()
dir.create(cache, showWarnings = FALSE, recursive = TRUE)
dir.create("output", showWarnings = FALSE)
fetch <- function(file, url, sha, magic) {
    path <- file.path(cache, file)
    if (!file.exists(path)) download.file(url, path, mode = "wb", quiet = TRUE)
    stopifnot(identical(readBin(path, "raw", length(magic)), as.raw(magic)),
              digest::digest(file = path, algo = "sha256") == sha)
    path
}
natural <- function(name, sha, file = paste0(name, ".zip")) {
    kind <- if (grepl("places", name)) "cultural" else "physical"
    url <- paste0("https://naturalearth.s3.amazonaws.com/", substr(name, 1, 3),
                  "_", kind, "/ne_", name, ".zip")
    path <- fetch(file, url, sha, c(80, 75, 3, 4))
    folder <- tempfile()
    unzip(path, exdir = folder)
    sf::st_read(file.path(folder, paste0("ne_", name, ".shp")), quiet = TRUE)
}
proof <- function(fig, name, width, height, dpi = 210) {
    zsave(fig, paste0("man/figures/", name, ".png"), width, height, dpi)
    zsave(fig, paste0("output/", name, ".pdf"), width, height, 450)
}

shore <- natural("50m_coastline",
    "640f805509b822f57f4840a2e18d9ff2412cf1cf6976124701c2789436166fde")
panel <- function(kind, colour, letter) {
    d <- read.csv(gzfile(file.path(cache, paste0(kind, ".csv.gz"))))
    n <- table(d$path)
    stopifnot(all(n > 366L), all(diff(d$path) %in% c(0, 1)),
              all(diff(d$day)[diff(d$path) == 0] == 1),
              all(d$lat >= -90 & d$lat <= 90), all(d$lon >= 0 & d$lon <= 360))
    heading <- sprintf("(%s)   %s paths   /   n = %s", letter,
                       if (kind == "cyclonic") "Cyclonic" else "Anticyclonic", length(n))
    zbasemap(projection = "+proj=eqc +lon_0=180 +datum=WGS84 +units=m +type=crs",
             extent = c(0, 360, -80, 85), coast = FALSE, title = heading) |>
        zlayer(d, type = "lines", group = "path", source_crs = 4326,
               colour = colour, alpha = .58, width_mm = .096) |>
        zlayer(shore, colour = "#263844", width_mm = .079) |>
        zframe(interval = c(60, 30), label_interval = c(60, 30), style = "plain", grid = TRUE)
}
a <- panel("cyclonic", "#C12B25", "a")
b <- panel("anticyclonic", "#1046AE", "b")
fig <- zfigure(a, b, ncol = 2, font = 8,
    title = "Long-lived mesoscale eddies",
    subtitle = "Uninterrupted daily paths longer than 365 days    /    1 January 1993 to 8 September 2023",
    caption = "AVISO+ META4.0 DT all satellites     /     Pacific-centred equidistant cylindrical projection     /     Natural Earth, 1:50 million")
proof(fig, "eddies", 180, 73, 360)
