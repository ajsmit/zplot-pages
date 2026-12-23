# zplot version 2.1.0.9035
# Missing values, zeroes and the edge of a survey
library(zplot)

# Separate the survey area from the measurements
x <- 1:50
y <- 1:36
# TRUE within the survey area
inside <- outer(y, x, function(y, x) x < 39 + 5 * sin(y / 6))
# Simulated counts
a <- outer(y, x, function(y, x) round(10 + 8 * cos((x + y) / 6)))
# Outside the survey
a[!inside] <- NA
# The instrument failed here
a[12:22, 14:18] <- NA
# Counts of zero
a[5:10, 7:13] <- 0

# Mark the instrument failure
# Inspect the counts
p <- zplot(a,
  coords = list(y = y, x = x), limits = c(0, 18),
  missing = "#E2EAED"
) |> zlabels(label = "Count")
print(p)

# Restrict the hatching
stopifnot(identical(dim(inside), dim(a)))
fig <- zmissing(p,
  domain = inside, by_position = TRUE, cross = TRUE,
  label = "Instrument gap"
)


zsave(fig, "t04.png", 176, 115, dpi = 180)

# Calculate the fraction of the survey area with valid counts. What would happen
# to this fraction if you divided by all the cells in the matrix instead?
# Fraction of the survey area with valid counts
mean(!is.na(a[inside]))
# Number of cells with a count of zero
sum(a == 0, na.rm = TRUE)
# The failed block has 11 rows and 5 columns
stopifnot(sum(is.na(a[inside])) == 11 * 5)

# What if the survey recorded cell corners?
if (requireNamespace("sf", quietly = TRUE)) {
  xe <- seq(0.5, ncol(a) + 0.5)
  ye <- seq(0.5, nrow(a) + 0.5)
  east <- outer(ye, xe, function(y, x) x)
  north <- outer(ye, xe, function(y, x) y)
  survey <- zmesh(a, x = east, y = north) |> zlabels(label = "Count")
  survey <- zdeclare(survey, local = list(
    origin = "Survey peg", bearing = 0, units = "m"
  ))
  zdescribe(survey)
  zsave(survey, "lesson04-corners.png", 154, 101, dpi = 215)
} else {
  message("For lesson04-corners.png install sf.")
}
