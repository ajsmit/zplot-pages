dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the checkout with a cache directory. Add --download to fetch
# missing Natural Earth archives on the first run. Subsequent runs are local.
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

download <- "--download" %in% args
if (!download && !file.exists(file.path(cache, "cities.zip")))
    stop("Supply the Natural Earth places archive or rerun with --download.")
places <- natural("10m_populated_places_simple",
    "2963ee08f7743f13f37d5243acd77a2f7a510e26a36c7e04b920f1b381f2b251", "cities.zip")
sites <- function(names, bounds) {
    sub <- places[places$nameascii %in% names & places$longitude >= bounds[1] &
                  places$longitude <= bounds[2] & places$latitude >= bounds[3] &
                  places$latitude <= bounds[4], ]
    stopifnot(setequal(names, sub$nameascii), !anyDuplicated(sub$nameascii))
    sub
}

# The Agulhas Bank. The isobaths have been generalised for cartography.
box <- c(14, 30, -39, -29)
coast <- zearth_data(scale = 10, depths = c(200, 1000, 3000, 5000),
                     cache = cache, download = download)
towns <- sites(c("Cape Town", "East London", "Port Elizabeth", "Mossel Bay", "Saldanha"), box)
towns$nameascii[towns$nameascii == "Port Elizabeth"] <- "Gqeberha"
p <- zbasemap(projection = "mercator", extent = box, graticule = FALSE, coast = FALSE) |>
    zearth(coast, colours = c(land = "#FBF7E9", ocean = "#DBF2EE", depth200 = "#A4D9D8",
        depth1000 = "#62B4BF", depth3000 = "#2A7094", depth5000 = "#19395C")) |>
    zlayer(towns, site = "nameascii", size_mm = 1.9, colour = "white", fill = "#803619") |>
    zframe(interval = 1, label_interval = 2, width_mm = 1)
stopifnot(identical(zmap_sources(p)$sha256, coast$sources$sha256))
fig <- zfigure(p, title = "The Agulhas Bank and adjacent basins",
               subtitle = "Southern Africa    /    Mercator projection",
               caption = "Natural Earth, 1:10 million     /     Generalised depth contours from SRTM Plus")
proof(fig, "agulhas-bank", 180, 163, 230)

# East African Great Lakes. A single set of layers can serve multiple views.
land <- zearth_data(scale = 10, layers = c("land", "coast", "lakes", "rivers", "borders"),
                    cache = cache, download = download)
box <- c(28, 39, -6, 4)
towns <- sites(c("Mwanza", "Kampala", "Kisumu", "Kigali", "Nairobi", "Arusha",
                 "Kigoma", "Bujumbura", "Bukoba"), box)
p <- zbasemap(projection = "mercator", extent = box, graticule = FALSE, coast = FALSE) |>
    zearth(land, colours = c(land = "#F7F4E9", lakes = "#93CAD7",
                             rivers = "#6DA7BE", borders = "#A19186"),
           width_mm = c(borders = .19, rivers = .16)) |>
    zlayer(towns, site = "nameascii", size_mm = 2, colour = "white", fill = "#862C19") |>
    zframe(interval = 1, label_interval = 2, style = "plain", grid = TRUE)
fig <- zfigure(p, title = "Lakes and rivers of East Africa",
               subtitle = "Lake Victoria and the surrounding region    /    Mercator projection",
               caption = "Natural Earth, 1:10 million     /     Brown lines mark international boundaries.")
proof(fig, "victoria", 158, 171, 210)

# All panels use the same extent on either side of 180 degrees.
views <- lapply(c(110, 50, 10), function(scale) {
    p <- zbasemap(projection = "mercator", central_longitude = 180,
                  extent = c(176, 182, -20, -15), coast = FALSE, graticule = FALSE,
                  title = sprintf("1:%d million", scale)) |>
        zearth(scale = scale, layers = c("land", "coast"), cache = cache, download = download,
               colours = c(ocean = "#E1F0F0", land = "#E1D1A4"), width_mm = c(coast = .15)) |>
        zframe(interval = 1, label_interval = 2, style = "plain", grid = TRUE,
               sides = if (scale == 110) c("bottom", "left") else "bottom")
    stopifnot(all(zmap_sources(p)$scale == scale))
    p
})
fig <- do.call(zfigure, c(views, list(ncol = 3, font = 8, title = "Fiji across the antimeridian",
    subtitle = "Three Natural Earth coastline scales    /    Mercator projection centred on 180\u00b0",
    caption = "All panels cover the same area. The labels above each panel give the scale of the source data.")))
proof(fig, "fiji", 184, 83, 240)
