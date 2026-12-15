# The Orange data in R give the age and trunk circumference of five trees.
library(zplot)
trees <- subset(Orange, Tree %in% c("1", "2", "5"))
trees$id <- paste("Tree", trees$Tree)
colours <- c("Tree 1" = "#28589A", "Tree 2" = "#00766A", "Tree 5" = "#AB4822")

panel <- function(heading, family, direction, mirror) {
    strokes <- zstrokes(line = .26, tick = .17, tick_length = 1.65,
                        tick_direction = direction, mirror_ticks = mirror)
    zplot(trees, "age", "circumference", type = "line", group = "id",
          xlab = "Age (days)", ylab = "Trunk circumference (mm)", title = heading,
          appearance = zplot_appearance(family = family, strokes = strokes)) |>
        zgroups(colours, symbols = c(5, 0, 8), markers = TRUE) |>
        zaxes(x = c(0, 1650), y = c(0, 225), xticks = seq(0, 1500, 300),
              yticks = seq(0, 200, 50))
}

fig <- zfigure(panel("Sans serif, outward ticks", "sans", "out", FALSE),
               panel("Serif, inward ticks", "serif", "in", TRUE),
               ncol = 2, font = 9)
zsave(fig, "type-ticks.png", 180, 89, dpi = 200)
zsave(fig, "type-ticks.pdf", 180, 89)
