# zplot version 2.1.0.9035
# A fault crossing a survey
# Geological maps use different lines for different structures. The line with
# teeth is a fault and the plain line is a contact between two rock units. We
# made up both lines to show the symbols, so they do not describe the geology of
# Maunga Whau.
library(zplot)
h <- volcano[, ncol(volcano):1]
x <- 10 * (seq_len(ncol(h)) - 1)
y <- 10 * (seq_len(nrow(h)) - 1)
a <- zplot(h, coords = list(y = y, x = x), aspect = "equal") |>
  zdeclare(units = "m") |>
  zlabels(xlab = "Easting (m)", ylab = "Northing (m)")
fig <- zline(a, c(40, 260, 580), c(120, 430, 670), "fault", colour = "white") |> zline(c(40, 270, 550), c(330, 640, 770), "contact", colour = "white")

zsave(fig, "e070.png", 124, 96, dpi = 225)
