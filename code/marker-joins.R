# zplot version 2.1.0.9033
# Simulated temperatures at two depths, every 15 minutes for one day.
library(zplot)
hour <- seq(0, 24, by = .25)
surface <- 17.8 + 1.35 * cos(2 * pi * (hour - 15) / 24) +
  .22 * sin(4 * pi * (hour - 11) / 24)
bottom <- 15.5 + .45 * cos(2 * pi * (hour - 18) / 24)
depth <- rep(c("upper", "lower"), each = length(hour))
colours <- c(upper = "#006963", lower = "#8D4025")

# The curves use every value. Symbols mark three-hour intervals.
record <- function(gap) {
  zplot(rep(hour, 2), c(surface, bottom),
    group = depth, type = "line",
    strokes = zstrokes(
      line = .28, axis = .21, grid = .08,
      tick_direction = "in", marker_gap = gap
    )
  ) |>
    zlabels(xlab = "Hour of day", ylab = zlabel("Temperature", "degC")) |>
    zgroups(colours,
      labels = c("2 m", "12 m"), markers = TRUE,
      marker_every = 12, symbols = c(21, 23), size_mm = 4.7,
      fill = NA, pattern = list("none", ztexture("hatch", 1, width_mm = .12, angle = 45))
    ) |>
    zaxes(
      x = c(-1.5, 25.5), y = c(14.5, 20), xticks = seq(0, 24, 6),
      yticks = 15:20
    )
}
wide <- zfigure(zlabels(record("through"), title = "Through the centres"),
  zlabels(record(0), title = "At the outlines"),
  ncol = 2, font = 9
)
narrow <- zfigure(record(.35), font = 9)
for (ext in c("png", "pdf", "svg")) {
  zsave(wide, paste0("marker-joins.", ext), 180, 83, dpi = 220)
  zsave(narrow, paste0("marker-joins-85.", ext), 85, 76, dpi = 220, output = zoutput(colour = "monochrome"))
}
