# Compare the arrowheads on the same path at each stroke weight.
library(zplot)
shapes <- c("stealth", "triangle", "open", "curved")
weights <- c("light", "standard", "heavy")
p <- zplot(matrix(1, 74, 180), coords = list(y = (1:74) - .5, x = (1:180) - .5),
           limits = c(0, 1), cmap = c("white", "white"), aspect = "equal",
           family = "sans", strokes = zstrokes())
centres <- 45 + 38 * (0:3)
rows <- c(51, 32, 13)
p <- zmark(p, centres, 66, "text", text = shapes, face = 2, size = 11) |>
    zmark(5, rows, "text", text = weights, just = "left", size = 10) |>
    zmark(5, rows - 8, "segments", 175, rows - 8, width_mm = .1, colour = "#CBDADD")
t <- seq(0, 1, length.out = 101)
for (i in seq_along(shapes)) {
    x <- centres[i] - 14
    for (j in seq_along(weights)) {
        y <- rows[j]
        w <- zstrokes(weights[j])$line
        p <- zmark(p, x, y + 3, "arrows", x + 28, y + 3,
                   width_mm = w, head = shapes[i], colour = "#193848") |>
            zmark(x + 28*t, y - 4 + 2*sin(2*pi*t), "line", arrow_at = .53,
                  width_mm = w, head = shapes[i], colour = "#08786F")
    }
}
fig <- zcompose(p, function(p, dpi) zdraw(p, dpi, bare = TRUE))
zsave(fig, "arrow-shapes.pdf", 180, 74)
zsave(fig, "arrow-shapes.png", 180, 74, dpi = 254)
