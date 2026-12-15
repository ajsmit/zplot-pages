dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root with zplot and rzarr installed.
library(zplot)
library(rzarr)
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")
map <- zplot(sst, at = list(time = "2019-11-15"), cmap = "thermal",
             limits = c(16, 28), contours = 21, contour_labels = TRUE,
             title = "a    15 November 2019")
section <- zplot(sst, index = list(lon = 30), cmap = "thermal",
                 limits = c(16, 28), contours = 21, contour_labels = TRUE,
                 title = "b    Along 11.475\u00b0E", xlab = "November 2019")
stopifnot(map$units == "degC", abs(map$x[30] - 11.475) < 1e-5,
          identical(map$z[, 30], section$z[, 15]))

mark <- function(p) {
    warm <- zstipple(p, function(z) z >= 24, "24 \u00b0C or warmer",
                     spacing_mm = 1.8, diameter_mm = .42)
    zhatch(warm, function(z) z < 19, "Below 19 \u00b0C", colour = "white",
           spacing_mm = 2.1, width_mm = .18, angle = 45, alpha = .9)
}
a <- mark(map)
b <- mark(section)
for (i in 1:2) {
    stopifnot(identical(a$patterns[[i]]$mask[, 30], b$patterns[[i]]$mask[, 15]))
    stopifnot(sum(a$patterns[[i]]$mask, na.rm = TRUE) == c(658, 340)[i],
              sum(is.na(a$patterns[[i]]$mask)) == 3294,
              sum(b$patterns[[i]]$mask, na.rm = TRUE) == c(646, 385)[i])
    print(table(a$patterns[[i]]$mask, useNA = "always"))
    print(table(b$patterns[[i]]$mask, useNA = "always"))
}
fig <- zfigure(a, b, ncol = 2, share = TRUE,
               title = "Sea surface temperature at the Angola\u2013Benguela front",
               subtitle = "Daily fields in November 2019",
               caption = "UK Met Office OSTIA     /     White contours mark 21 \u00b0C     /     Grey indicates missing values")
dir.create("output", showWarnings = FALSE)
zsave(fig, "man/figures/patterns.png", 210, 142, dpi = 180)
zsave(fig, "output/patterns.pdf", 210, 142, dpi = 300)
unlink(store, recursive = TRUE)
