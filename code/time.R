dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Reproduce the daily section and the deliberate sampling gaps.
library(zplot)
library(rzarr)

time_example <- function() {
    store <- zarr_example(example = "ostia")
    on.exit(unlink(store, recursive = TRUE))
    sst <- zarr_lazy(store, "sea_surface_temperature")
    plan <- zinspect(sst, index = list(lon = 30))
    print(plan)
    stopifnot(plan$retained_cells == 2400, plan$read_bytes == 9600,
              abs(plan$coords$lon - 11.475) < 1e-5)
    source <- zplot(sst, index = list(lon = 30))
    stopifnot(!anyNA(source$z), identical(as.numeric(source$x),
              as.numeric(as.Date("2019-11-01") + 0:29)))
    # Remove three dates and retain a fourth date with missing measurements.
    keep <- setdiff(1:30, 11:13)
    values <- source$z[, keep]
    values[, match(22, keep)] <- NA_real_
    coords <- list(lat = as.numeric(source$y), time = source$x[keep])
    panel <- function(method, title) {
        zplot(values, coords = coords, time_step = 1, interpolate = method, title = title,
              xlab = "November 2019", label = "Sea surface temperature (\u00b0C)",
              units = "degC", cmap = "thermal", limits = c(16, 28), missing = "#BAC6CD",
              contours = 20, contour_labels = TRUE)
    }
    a <- panel("native", "a    Native cells")
    b <- panel("bilinear", "b    Bilinear display")
    stopifnot(identical(a$z, b$z), identical(a$x, b$x), identical(a$y, b$y),
              identical(a$limits, b$limits), sum(is.na(b$z)) == 80)
    fig <- zfigure(a, b, ncol = 2, share = TRUE,
                   title = "Sampling gaps in a daily temperature section",
                   subtitle = "Angola\u2013Benguela front at 11.475\u00b0E    /    November 2019",
                   caption = "UK Met Office OSTIA with simulated gaps     /     White marks omitted dates (11\u201313 Nov)     /     Grey marks missing values (22 Nov)")
    dir.create("output", showWarnings = FALSE)
    zsave(fig, "man/figures/time.png", 210, 127, dpi = 180)
    zsave(fig, "output/time.pdf", 210, 127, dpi = 300)
}
time_example()
