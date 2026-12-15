dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root. An optional argument names a local ERSST file.
library(zplot)

args <- commandArgs(trailingOnly = TRUE)
if (length(args)) {
    path <- args[1]
} else {
    path <- tempfile(fileext = ".nc")
    download.file(paste0("https://psl.noaa.gov/thredds/fileServer/Datasets/",
                         "noaa.ersst.v5/sst.mon.ltm.1991-2020.nc"), path, mode = "wb")
}
stopifnot(identical(rawToChar(readBin(path, "raw", 3L)), "CDF"))
jan <- zplot(path, variable = "sst", index = list(time = 1), cmap = "thermal",
             label = "Sea surface temperature (\u00b0C)", limits = c(-2, 28),
             interpolate = "bilinear", missing = "#E4E9EC",
             contours = c(5, 15, 25), contour_labels = TRUE,
             contour_colour = c("white", "#1A3B4C", "white"))
stopifnot(identical(dim(jan$z), c(89L, 180L)), identical(jan$units, "degC"))
region <- zmap(jan, projection = "lambert", extent = c(-6, 54, -57, -15))
region$title <- "a    Southern Africa"
cap <- zmap(jan, projection = "south_polar", extent = c(-180, 180, -89, -39),
            central_longitude = 20)
cap$title <- "b    Southern Ocean"
fig <- zfigure(region, cap, ncol = 2, share = TRUE,
               title = "January sea surface temperature",
               subtitle = "1991\u20132020 climatology    /    Lambert conformal conic and south polar stereographic",
               caption = "NOAA ERSST v5     /     Bilinear display of the 2\u00b0 grid     /     Grey indicates missing values")
dir.create("output", showWarnings = FALSE)
zsave(fig, "man/figures/projections.png", 210, 155, dpi = 180)
zsave(fig, "output/projections.pdf", 210, 155, dpi = 300)
