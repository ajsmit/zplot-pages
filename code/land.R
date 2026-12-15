dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Beck et al. (2023), https://doi.org/10.1038/s41597-023-02549-6
library(zplot)
library(sf)
library(terra)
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

path <- fetch("kg.tif", paste0("https://data.naturalcapitalalliance.stanford.edu/",
              "download/global/koppen_geiger_climatezones/koppen_geiger_climatezones_1991_2020_1km.tif"),
              "3b5a7ddda98e501d7045a7dc35951d22b486630aee4ac015dde04e0d1216a9d0",
              c(73, 73, 43, 0))
climate <- rast(path)
stopifnot(all(dim(climate) == c(21600, 43200, 1)), is.lonlat(climate))
towns <- natural("10m_populated_places_simple",
    "2963ee08f7743f13f37d5243acd77a2f7a510e26a36c7e04b920f1b381f2b251", "cities.zip")
codes <- c(Af = "#8276D1", Am = "#869FEC", Aw = "#AACFED",
           BWh = "#F8A6A0", BWk = "#F9D4C6", BSh = "#F7C67E", BSk = "#FDE7AD",
           Csa = "#FFEA72", Csb = "#DBCA70", Csc = "#BFA66F",
           Cwa = "#AEE3B8", Cwb = "#75B990", Cwc = "#45947D",
           Cfa = "#D6E592", Cfb = "#97D178", Cfc = "#66AA5B",
           Dsa = "#E895D2", Dsb = "#CA7BAD", Dsc = "#DEB1C9", Dsd = "#A9849F",
           Dwa = "#DDD7F9", Dwb = "#BDBDE4", Dwc = "#9A93BE", Dwd = "#76608C",
           Dfa = "#77D9E8", Dfb = "#A9DFEB", Dfc = "#8EBCC3", Dfd = "#6592AB",
           ET = "#E4E1DA", EF = "#BABDC0")
groups <- rep(letters[1:9], c(3, 4, 3, 3, 3, 4, 4, 4, 2))
panel <- function(r, world, ...) {
    values <- as.matrix(r, wide = TRUE)
    use <- sort(unique(as.vector(values[is.finite(values)])))
    if (world) stopifnot(all(use == 1:30))
    zmap(values, coords = list(lat = yFromRow(r, 1:nrow(r)), lon = xFromCol(r, 1:ncol(r))),
         coast = FALSE, graticule = FALSE, missing = "white", ..., label = "K\u00f6ppen\u2013Geiger climate classes") |>
        zclasses(codes[use], values = use, groups = groups[use])
}
# Preserve the geographic registration of the sampled cell centres.
world <- spatSample(climate, size = c(1800, 3600), method = "regular", as.raster = TRUE)
selected <- c("Mexico City", "Buenos Aires", "London", "Lagos", "Cape Town",
           "Cairo", "New Delhi", "Beijing", "Tokyo", "Melbourne")
ordered <- towns[order(-towns$pop_max), ]
cities <- ordered[match(selected, ordered$nameascii), ]
cities$id <- seq_along(selected)
stopifnot(!anyNA(cities$nameascii), all(cities$nameascii == selected))
p <- panel(world, TRUE, projection = "robinson", extent = c(-180, 180, -57, 85), border = FALSE) |>
    zlayer(towns, fill = "#9D271A", colour = NA, size_mm = .29, alpha = .76,
           label = "Populated places") |>
    zlayer(cities, fill = "#11191E", colour = "white", width_mm = .17, size_mm = 2.1,
           site = "id", label = "Selected cities")
key <- paste(cities$id, selected)
fig <- zfigure(p, title = "Climate and settlement across continents",
    subtitle = "1991\u20132020 climate classes    /    Robinson projection",
    caption = paste(paste(key[1:5], collapse = "     "), paste(key[6:10], collapse = "     "),
        "Beck et al. (2023), sampled at 0.1\u00b0     /     Natural Earth populated places, 1:10 million",
        sep = "\n"))
proof(fig, "climate", 196, 154, 240)

region <- crop(climate, ext(11, 36, -36, -16))
cities <- subset(towns, nameascii %in% c("Windhoek", "Upington", "Cape Town",
    "Johannesburg", "Gaborone", "Maputo", "Durban", "Harare", "Bloemfontein"))
p <- panel(region, FALSE, projection = "mercator") |>
    zlayer(cities, site = "nameascii", fill = "#192636", colour = "white", size_mm = 1.9) |>
    zframe(interval = 1, label_interval = 5, width_mm = .95)
fig <- zfigure(p, title = "Climate regions of southern Africa",
    subtitle = "1991\u20132020    /    Mercator projection",
    caption = "Climate classes from Beck et al. (2023), 30 arc seconds     /     Selected cities from Natural Earth")
proof(fig, "southern-africa", 174, 183)
