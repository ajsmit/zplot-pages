# The same stretch of the south-western Cape coast in two coordinate systems.
# The upper maps use angular coordinates. The lower maps use UTM zone 34S.
library(zplot)

# Cache the Natural Earth layers after the first download.
land <- zearth_data(10, layers = c("land", "coast", "rivers", "lakes"),
                    depths = c(200, 1000, 3000), download = TRUE)
base_map <- function(...) {
    zbasemap(..., coast = FALSE) |>
        zearth(land, key = FALSE, colours = c(depth200 = "#BEDFE5", depth1000 = "#95C8D9",
                                              depth3000 = "#71A8C3"))
}
cape <- c(17, 23, -36, -31)
all_sides <- c("bottom", "top", "left", "right")
conic <- base_map(projection = "lambert", extent = cape, title = "A   Lambert conformal conic")
a <- zcartography(conic, labels = "degrees", interval = 1, frame = "graduated",
                  sides = all_sides)
b <- zcartography(zrotate(zedit(conic, title = "B   Map rotated by 20 degrees"), 20),
                  labels = "degrees", interval = 1, frame = "graduated")

# Eastings and northings refer to the unrotated grid in metres.
utm <- base_map(projection = 32734, extent = cape, graticule = FALSE,
                 title = "C   UTM zone 34S")
regional <- zcartography(utm, labels = "metres", metric_interval = 100000, frame = "graduated")
zoom <- base_map(projection = 32734, extent = cape, graticule = FALSE,
                  projected_extent = c(200000, 400000, 6120000, 6320000),
                  title = "D   Cape Peninsula and False Bay")
d <- zcartography(zoom, labels = "metres", metric_interval = 50000, frame = "graduated")
fig <- zfigure(a, b, regional, d, ncol = 2, font = 10,
               title = "Coordinate grids along the Cape coast",
               caption = "Natural Earth, 1:10 million. Blue shading deepens at 200, 1,000 and 3,000 m.")
zsave(fig, "boundaries.png", 200, 210, dpi = 216)
zsave(fig, "boundaries.pdf", 200, 210, dpi = 216)
