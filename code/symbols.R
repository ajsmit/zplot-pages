# zplot version 2.1.0.9033
# Symbols for maps and field observations
# Use this sheet to find the name of a symbol or a line. The names are the values
# that you give to zsymbol() and zline().

# Load the package
library(zplot)

# A function that makes an empty sheet without axes
empty_sheet <- function(title) {
  sheet <- zplot(c(0, 100), c(0, 110), aspect = "equal") |> zlabels(title = title)
  sheet$empty <- TRUE
  sheet$blank <- TRUE
  sheet
}

# The height of each row on the sheet
row <- seq(110, 0, by = -10)

# ---- a. Points ----

# The name of each symbol in zplot, and the text beside the symbol
points <- c(
  station = "Station",
  survey = "Survey mark",
  settlement = "Settlement",
  spot = "Spot height",
  buoy = "Buoy",
  mooring = "Mooring",
  gauge = "Tide gauge",
  weather = "Weather station",
  quadrat = "Quadrat",
  woodland = "Woodland",
  wetland = "Wetland",
  sounding = "Sounding (m)"
)

# Draw one symbol in each row
a <- empty_sheet("a    Survey and settlement")
for (i in 1:12) {
  a <- zsymbol(a, 10, row[i], names(points)[i], size_mm = 3.2, fill = "#EAC074")
}
a <- zmark(a, rep(24, 12), row, "text", text = points, just = "left", size = 8)

# ---- b. Lines ----

# The name, text, colour and width of each line
lines <- read.csv(strip.white = TRUE, text = "
  name,     text,            colour,  width
  road,     Road,            #283B43, 0.9
  rail,     Railway,         #283B43, 0.32
  stream,   Stream,          #186DA7, 0.32
  seasonal, Seasonal stream, #186DA7, 0.32
  boundary, Boundary,        #283B43, 0.32
  fault,    Thrust fault,    #283B43, 0.32
  contact,  Contact,         #283B43, 0.32
  cold,     Cold front,      #186DA7, 0.32
  warm,     Warm front,      #C04832, 0.32
  transect, Transect,        #283B43, 0.32
  habitat,  Habitat limit,   #37815B, 0.32
  coast,    Coastal segment, #DA8B26, 0.9
")

# Draw one line in each row
b <- empty_sheet("b    Lines and boundaries")
for (i in 1:12) {
  b <- zline(
    b,
    x = c(2, 28), y = c(row[i], row[i]),
    type = lines$name[i],
    colour = lines$colour[i],
    width_mm = lines$width[i],
    spacing_mm = 3.2
  )
}
b <- zmark(b, rep(35, 12), row, "text", text = lines$text, just = "left", size = 8)

# ---- c. Directions ----

# The text in each row
speeds <- c(0, 5, 10, 50, 65, 105)
directions <- c(
  "Bedding", "Foliation",
  paste(speeds, "kn"),
  "10 kn south", "Current to east"
)

c <- empty_sheet("c    Orientation and flow") |>
  # The direction and the dip of rock layers (in degrees)
  zsymbol(14, 110, "bedding", size_mm = 4.4, strike = 0, dip = 35) |>
  zsymbol(14, 100, "foliation", size_mm = 4.4, dip_direction = 90, dip = 60) |>
  # Wind from the east at six speeds (in knots)
  zbarbs(
    x = rep(7, 6), y = seq(80, 30, by = -10),
    speed = speeds, bearing = rep(90, 6),
    length_mm = 7, spacing_mm = 0,
    hemisphere = "north"
  ) |>
  # The barbs are on the other side in the Southern Hemisphere
  zbarbs(x = 7, y = 20, speed = 10, bearing = 90, hemisphere = "south") |>
  # A current that flows to the east
  zvectors(x = 7, y = 0, u = 1, v = 0, key = FALSE) |>
  # The text beside the symbols (the third row is empty)
  zmark(
    rep(34, 10), c(110, 100, seq(80, 20, by = -10), 0),
    "text",
    text = directions, just = "left", size = 8
  )

# ---- Combine the panels ----

fig <- zfigure(
  a, b, c,
  ncol = 3,
  font = 9,
  title = "Symbols for field observations and maps",
  subtitle = "Project symbols and schematic line styles    /    Wind barbs in knots",
  caption = "Wind from the east, northern convention unless marked south. Sounding depths require a stated vertical datum on the map."
)

# Save the figure (width and height in mm)
zsave(fig, "symbols.png", width = 185, height = 105, dpi = 210)
