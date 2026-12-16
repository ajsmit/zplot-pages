# zplot version 2.1.0.9003
# Transparent symbols mark the same coordinates as the connector endpoints.
library(zplot)
ink <- "#193848"
teal <- "#007970"
rust <- "#B64E26"
page <- zplot(matrix(1, 88, 180), cmap = c("white", "white"),
              limits = c(0, 1), aspect = "equal", family = "sans",
              strokes = zstrokes(line = .38, head = "curved"))
label <- function(p, x, y, text, ...) {
    zmark(p, x, y, "text", text = text, colour = ink, ...)
}
page <- page |>
    label(9, 81, "Symbol boundaries", size = 13, face = 2, just = "left") |>
    label(98, 81, "Bézier paths", size = 13, face = 2, just = "left") |>
    zmark(90, 6, "segments", 90, 82, width_mm = .15, colour = "#C5D5DA")

# The connectors come after the points on the left and before the points
# on the right. The same outlines determine where the paths end.
x <- c(15, 45, 75)
y <- c(60, 68, 60)
page <- page |>
    zmark(x, y, size_mm = c(11, 13, 10), pch = c(21, 23, 22), colour = ink, fill = NA) |>
    zmark(x[1:2], y[1:2], "segments", x[2:3], y[2:3], arrow_at = .58, colour = teal) |>
    label(45, 49, "Direction between observations", size = 9) |>
    zmark(15, 27, "arrows", 75, 32, head = "stealth", size_mm = 4, colour = rust) |>
    zmark(c(15, 75), c(27, 32), pch = c(24, 25), size_mm = 12, fill = NA, colour = ink) |>
    label(45, 10, "Arrow ending on a triangle", size = 9)

page <- page |>
    zmark(106, 61, "arrows", 164, 61, bend = 39, head = "open", colour = teal) |>
    zmark(164, 61, "arrows", 106, 61, bend = 24, head = "stealth", colour = rust) |>
    zmark(c(106, 164), 61, size_mm = 12, pch = c(22, 21), fill = NA, colour = ink) |>
    label(135, 49, "Outward and return paths", size = 9) |>
    zmark(106, 30, "segments", 164, 30, control = rbind(c(128, 2), c(142, 58)),
          arrow_at = c(.29, .72), colour = teal) |>
    zmark(c(106, 164), 30, size_mm = 11, pch = c(21, 23), fill = NA, colour = ink) |>
    label(135, 10, "Two control points", size = 9)
fig <- zcompose(page, function(p, dpi) zdraw(p, dpi, bare = TRUE))
for (ext in c("png", "pdf", "svg"))
    zsave(fig, paste0("bezier-links.", ext), 180, 88, dpi = 200)
