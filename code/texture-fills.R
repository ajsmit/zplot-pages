# zplot version 2.1.0.9034
# The three panels use the same simulated kelp blade lengths at three depths.
library(zplot)
depth <- factor(rep(c("2 m", "5 m", "8 m"), each = 11),
                levels = c("2 m", "5 m", "8 m"))
blade <- c(38, 39, 47, 50, 51, 53, 56, 58, 59, 62, 68,
           26, 33, 34, 37, 39, 43, 44, 46, 49, 51, 57,
           13, 19, 22, 26, 27, 28, 30, 33, 34, 37, 40)
ink <- "#183C46"
pattern <- list(ztexture("hatch", 1.4), ztexture("dots", 1.25, .44),
                ztexture("cross", 1.7, width_mm = .13))
panel <- function(type, title) {
    zdistribution(blade, type, depth, colour = ink, title = title, pattern = pattern) |>
        zaxes(y = c(0, 75), yticks = seq(0, 60, 20)) |>
        zlabels(ylab = "Blade length (cm)")
}
range_by_depth <- lapply(split(blade, depth), function(x) c(min(x), median(x), max(x)))
points <- zplot(rep(1:3, 3), unlist(range_by_depth), group = rep(levels(depth), each = 3),
               type = "scatter") |>
  zlabels(title = "Range and median", ylab = "Blade length (cm)") |>
    zgroups(setNames(rep(ink, 3), levels(depth)), symbols = c(21, 22, 23),
            size_mm = 6, pattern = pattern) |>
    zaxes(x = c(.4, 3.6), y = c(0, 75), yticks = seq(0, 60, 20),
          xticks = 1:3, xlabels = c("Min", "Median", "Max"))
fig <- zfigure(points, panel("bar", "Means"), panel("box", "Box and whiskers"),
               ncol = 3, font = 9)
for (ext in c("png", "pdf", "svg"))
    zsave(fig, paste0("texture-fills.", ext), 210, 82, dpi = 220)
