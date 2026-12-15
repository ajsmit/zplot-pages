dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Six illustrative fields on a common grid off California.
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

window <- c(-128, -120, 35, 42)
# Clip well outside the displayed extent so no artificial edge is visible.
clip <- function(x) {
    g <- st_geometry(x)
    g <- st_crop(st_set_crs(g, NA), xmin = -129, xmax = -119, ymin = 34, ymax = 43)
    st_set_crs(g, 4326)
}
land <- clip(natural("10m_land",
    "e547d749445eaa0964aba76738090ec88f5e63c4585122170f98c67a7ea922dc"))
rivers <- clip(natural("10m_rivers_lake_centerlines",
    "ded71b01870855ccfe19b51f2ec14c9bb48fae23c0e9f3c11974d426433b5c38"))
lat <- seq(35.025, 41.975, .05)
lon <- seq(-127.975, -120.025, .05)
x <- outer(lat, lon, function(y, x) x + 123 + .48 * (y - 38))
y <- outer(lat, lon, function(y, x) y + x * 0)
plume <- exp(-((x + .4 - .38 * sin(3 * y)) / 1.3)^2)
wave <- cos(1.1 * x + y) * sin(y * 1.8 - x)
fields <- list(16 - .7 * (y - 38) - 4 * plume + wave,
               2.1 + 2 * wave + 4 * plume,
               9 + 2.5 * cos(x + .5 * y) + 3 * plume,
               .16 + .11 * wave + .28 * plume,
               23 + 9 * sin(x / 2 + y) + 4 * wave,
               33 + .55 * plume - .15 * wave + .12 * (y - 38))
labels <- c("Temperature (\u00b0C)", "Chlorophyll (mg/m\u00b3)", "Wind speed (m/s)",
            "Current speed (m/s)", "Mixed layer (m)", "Salinity")
palettes <- c("thermal", "forest", "Viridis", "Plasma", "tide", "ag_GrnYl")
panels <- lapply(seq_along(fields), function(i) {
    edges <- c(if (i > 3) "bottom", if (i %% 3 == 1) "left")
    zmap(fields[[i]], coords = list(lat = lat, lon = lon), projection = "mercator",
         extent = window, coast = FALSE, graticule = FALSE, key = "right",
         label = labels[i], cmap = palettes[i], title = paste0("(", letters[i], ")")) |>
        zlayer(land, fill = "#F2EFDA", colour = "#283739", width_mm = .14) |>
        zlayer(rivers, colour = "#77ACC6", width_mm = .105) |>
        zframe(style = "plain", interval = 1, label_interval = c(2, 1),
               grid = TRUE, sides = as.character(edges))
})
fig <- do.call(zfigure, c(panels, list(ncol = 3, font = 7.5,
    title = "Coastal fields off California",
    subtitle = "Simulated values on a common 0.05\u00b0 grid    /    Mercator projection",
    caption = "Natural Earth land and rivers, 1:10 million     /     Each panel has an independent colour scale.")))
proof(fig, "coast", 187, 139, 240)
