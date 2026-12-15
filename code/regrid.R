dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root with rzarr, zplot and ragg installed.
library(rzarr)
library(zplot)

compare_grids <- function() {
    store <- zarr_example(example = "ostia")
    on.exit(unlink(store, recursive = TRUE))
    field <- zarr_lazy(store, "sea_surface_temperature")
    day <- zarr_sel(field, time = "2019-11-15", method = "exact")
    xy <- zarr_coords(store, "sea_surface_temperature")
    # Include all original centres and their midpoints. Avoid extrapolation.
    finer <- function(x) sort(c(x, x[-length(x)] + diff(x) / 2))
    fine <- zarr_regrid(day, finer(xy$lon), finer(xy$lat), method = "bilinear")
    # Group four centres on each axis. Stored coordinates have rounding error.
    coarser <- function(x) colMeans(matrix(x, nrow = 4))
    coarse <- zarr_regrid(day, coarser(xy$lon), coarser(xy$lat),
                          method = "area", na.rm = FALSE)
    filtered <- zarr_smooth(zarr_smooth(day, along = "lon", sigma = 1),
                            along = "lat", sigma = 1)
    # A missing source gives a missing condition in zarr_where.
    masked <- zarr_where(day == day, filtered)
    stopifnot(all(vapply(list(fine, coarse, filtered, masked), inherits,
                         logical(1), "rzarr_lazy")))
    panel <- function(x, title) {
        zplot(x, title = title, cmap = "thermal", limits = c(16, 28), contours = 20,
              label = "Sea surface temperature (\u00b0C)")
    }
    a <- panel(day, "a    Original grid")
    b <- panel(fine, "b    Bilinear interpolation")
    smoothed <- panel(masked, "c    Gaussian smoothing")
    d <- panel(coarse, "d    Area means")
    added <- sum(is.na(a$z) & is.finite(zplot(filtered)$z))
    message("Missing cells assigned estimates before masking: ", added)
    stopifnot(identical(is.na(a$z), is.na(smoothed$z)),
              identical(dim(a$z), c(80L, 80L)), identical(dim(b$z), c(159L, 159L)),
              identical(dim(d$z), c(20L, 20L)))
    # Check a complete patch against independent calculations.
    x <- a$z[1:4, 1:4]
    # Compare with the regular-grid approximation at this latitude.
    weights <- outer(cos(a$y[1:4] * pi / 180), rep(1, 4))
    stopifnot(all(is.finite(x)),
              abs(b$z[2, 2] - mean(x[1:2, 1:2])) < 1e-7,
              abs(d$z[1, 1] - weighted.mean(x, weights)) < 1e-7,
              identical(zplot(day)$z, a$z))
    zfigure(a, b, smoothed, d, ncol = 2, share = TRUE,
            title = "The Angola\u2013Benguela front",
            subtitle = "Sea surface temperature on 15 November 2019",
            caption = "UK Met Office OSTIA     /     White lines mark 20 \u00b0C     /     Grey indicates missing values")
}

fig <- compare_grids()
dir.create("output", showWarnings = FALSE)
zsave(fig, "man/figures/regrid.png", width = 188, height = 207, dpi = 160)
zsave(fig, "output/regrid.pdf", width = 188, height = 207)
