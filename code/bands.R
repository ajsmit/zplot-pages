dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root with zplot and rzarr installed.
library(zplot)
library(rzarr)

band_example <- function() {
    store <- zarr_example(example = "ostia")
    on.exit(unlink(store, recursive = TRUE))
    sst <- zarr_lazy(store, "sea_surface_temperature")
    panel <- function(day, title, render) {
        p <- zplot(sst, at = list(time = as.Date(day)), title = title,
                   cmap = "thermal", label = "Sea surface temperature (\u00b0C)",
                   contours = c(19, 21, 23, 25), index_contours = c(21, 25),
                   contour_labels = TRUE, contour_colour = c("white", "white", "#293D45", "white"))
        zbands(p, breaks = 18:26, render = render)
    }
    a <- panel("2019-11-01", "a    1 November", "vector")
    b <- panel("2019-11-30", "b    30 November", "raster")
    fig <- zfigure(a, b, ncol = 2, share = TRUE,
                   title = "The Angola\u2013Benguela front in November 2019",
                   subtitle = "Daily sea surface temperature    /    Index contours at 21 and 25 \u00b0C",
                   caption = "UK Met Office OSTIA     /     Pointed ends indicate open intervals     /     Grey marks gaps in the contour surface")
    stopifnot(identical(fig$panels[[1]]$band_scale, fig$panels[[2]]$band_scale))
    dir.create("output", showWarnings = FALSE)
    zsave(fig, "man/figures/bands.png", 202, 138, dpi = 180)
    zsave(fig, "output/bands.pdf", 202, 138, dpi = 300)

    marked <- function(title, ...) {
        p <- zplot(sst, ..., title = title, cmap = "thermal",
                   bands = c(18:22, 24, 26), contours = c(19, 22),
                   contour_labels = TRUE, contour_colour = c("white", "#243646"))
        p <- zhatch(p, function(z) z < 19, "Below 19 \u00b0C", colour = "white",
                    cross = TRUE, spacing_mm = 2.8)
        zstipple(p, function(z) z > 24, "Above 24 \u00b0C", colour = "#1B2431")
    }
    section <- marked("a    Along 11.475\u00b0E", index = list(lon = 30), xlab = "November 2019")
    map <- marked("b    15 November", at = list(time = "2019-11-15"))
    stopifnot(abs(map$x[30] - 11.475) < 1e-5, identical(section$z[, 15], map$z[, 30]))
    for (i in 1:2)
        stopifnot(identical(section$patterns[[i]]$mask[, 15], map$patterns[[i]]$mask[, 30]))
    fig <- zfigure(section, map, ncol = 2, share = TRUE,
                   title = "Daily temperatures at the Angola\u2013Benguela front",
                   caption = "UK Met Office OSTIA     /     Patterns mark individual grid cells     /     Grey marks gaps in the contour surface")
    zsave(fig, "man/figures/band-masks.png", 201, 146, dpi = 180)
    zsave(fig, "output/band-masks.pdf", 201, 146, dpi = 300)
}
band_example()
