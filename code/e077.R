# Survey effort and non-detection
# Distinguish zero counts from unsurveyed stations. Mark low positive counts separately from absences.
library(zplot)
set.seed(3)
a <- matrix(rpois(48, 2), 4, dimnames = list(LETTERS[1:4], NULL))
effort <- c(0, 2, 1, 2, 1, 2, 0, 1, 1, 1, 2, 1)
fig <- zabundance(a, effort, below = a == 1)

zsave(fig, "e077.png", 168, 121, dpi = 165)
