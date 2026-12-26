# zplot version 2.1.0.9036
# Enlarge a region of an ordination without changing site scores.
# Here the points are simulated so you can check each name and position.
library(zplot)
set.seed(16)
scores <- cbind(
  Axis1 = c(rnorm(18, -.5, .06), .7, .9, .5, -.8),
  Axis2 = c(rnorm(18, .1, .06), -.7, .4, .9, -.5)
)
p <- zordination(scores, labels = sprintf("S%02d", 1:22), title = "Survey sites")
proposal <- zenlarge(p, width_mm = 105, height_mm = 178, device = "png", dpi = 225)
print(proposal$candidates)

# Inspect the proposed bounds. Here we select a region around the western sites.
fig <- zenlarge(p, x = c(-.73, -.27), y = c(-.14, .37), approve = TRUE)
proof <- zsave(fig, "score-detail.png", 105, 178, dpi = 225, layout_report = TRUE)
print(subset(proof$labels, status == "skipped" & reason != "outside panel"))
