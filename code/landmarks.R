# zplot version 2.1.0.9037
# Cartographic symbols at two printed sizes.
library(zplot)
symbols <- c(
  "summit", "pass", "viewpoint", "park",
  "rail_stop", "cableway", "lighthouse", "harbour",
  "hospital", "church", "home", "museum"
)
x <- rep(c(14, 41, 68, 95), 3)
y <- rep(c(55, 34, 13), each = 4)
p <- zplot(c(0, 109), c(0, 65), aspect = "equal")
p$blank <- p$empty <- TRUE
fig <- p |>
  zsymbol(x - 3, y, symbols, size_mm = 5, colour = "#153D44") |>
  zsymbol(x + 3, y, symbols, size_mm = 3, colour = "#A54429") |>
  zmark(x, y - 6, "text", text = symbols, size = 9)
fig <- zfigure(fig,
  title = "Landmarks and transport",
  subtitle = "Vector symbols at 5 mm and 3 mm   /   Names for zsymbol()"
)
zsave(fig, "landmarks.png", 170, 125, dpi = 220)
zsave(fig, "landmarks.pdf", 170, 125)
