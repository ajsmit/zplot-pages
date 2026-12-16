# zplot version 2.1.0.9008
# Survey effort and non-detection
# Did we find no animals, or did we not look? This figure separates the two. A
# zero at a surveyed station is an observation, whereas a station with zero
# effort has no information at all. Dots mark counts of one, which we treat here
# as being below the limit of detection.
library(zplot)
set.seed(3)
a <- matrix(rpois(48, 2), 4, dimnames = list(LETTERS[1:4], NULL))
effort <- c(0, 2, 1, 2, 1, 2, 0, 1, 1, 1, 2, 1)
fig <- zabundance(a, effort, below = a == 1)

zsave(fig, "e077.png", 124, 96, dpi = 225)
