# zplot version 2.1.0.9038
# Four figures for particular questions
# Is there a cycle in a time series? How does the direction of a current change?
# Are measurements correlated? What are the proportions of three parts?

# Load the package
library(zplot)

# Simulate hourly observations with cycles of 24 hours and 8 hours
hour <- 1:192
observations <- sin(2 * pi * hour / 24) + 0.3 * sin(2 * pi * hour / 8)

# The periodogram has a peak at each cycle
a <- zspectrum(observations, unit = "hour", title = "Hourly observations")

# Simulate the two components of a current that rotates
east <- sin(2 * pi * hour / 48)
north <- 0.65 * cos(2 * pi * hour / 48)
b <- zpolar(east = east, north = north, title = "Velocity components")

# The correlations among four iris measurements, with shorter names
flowers <- iris[1:4]
names(flowers) <- c("SL", "SW", "PL", "PW")
c <- zcorrelation(flowers, title = "Iris measurements")

# Three of the measurements as proportions of their sum
d <- zternary(
  as.matrix(flowers[c("SL", "SW", "PL")]),
  normalise = TRUE,
  title = "Relative dimensions"
)

# Place the panels in two columns
fig <- zfigure(a, b, c, d, ncol = 2, font = 8)

# Save the figure (width and height in mm)
zsave(fig, "special.png", width = 174, height = 145, dpi = 210)
