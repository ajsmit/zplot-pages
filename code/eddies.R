# zplot version 2.1.0.9020
# The paths of long-lived eddies
# Where do eddies that last longer than a year travel? Each line is the path of
# one eddy between 1993 and 2023. Run eddy_tracks.py first to make the two CSV
# files, and place them in your working directory.

# Load the packages
library(rnaturalearth)
library(zplot)

# Prepare the data (base R)
# One row for each day, with the number of the path
cyclonic <- read.csv("cyclonic.csv.gz")
anticyclonic <- read.csv("anticyclonic.csv.gz")

# Draw the figure (zplot)
# Download the coastline
coastline <- ne_download(scale = 50, type = "coastline", category = "physical")

# A function that draws the paths of one type of eddy
draw_paths <- function(paths, title, colour) {
  zbasemap(
    # An equidistant map with the Pacific Ocean in the centre
    projection = "+proj=eqc +lon_0=180 +datum=WGS84 +units=m +type=crs",
    extent = c(0, 360, -80, 85), # West, east, south and north
    coast = FALSE,
    title = paste0(title, " paths   /   n = ", length(unique(paths$path)))
  ) |>
    zlayer(
      paths,
      type = "lines",
      group = "path",
      source_crs = 4326, # The code for longitude and latitude
      colour = colour, alpha = 0.58, width_mm = 0.096
    ) |>
    zlayer(coastline, colour = "#263844", width_mm = 0.079) |>
    zframe(
      interval = c(60, 30), # Longitude and latitude
      label_interval = c(60, 30),
      style = "plain",
      grid = TRUE
    )
}

# Draw the two types of eddy side by side
fig <- zfigure(
  draw_paths(cyclonic, "(a)   Cyclonic", "#C12B25"),
  draw_paths(anticyclonic, "(b)   Anticyclonic", "#1046AE"),
  ncol = 2,
  font = 8,
  title = "Long-lived mesoscale eddies",
  subtitle = "Uninterrupted daily paths longer than 365 days    /    1 January 1993 to 8 September 2023",
  caption = "AVISO+ META4.0 DT all satellites     /     Pacific-centred equidistant cylindrical projection     /     Natural Earth, 1:50 million"
)

# Save the figure (width and height in mm)
zsave(fig, "eddies.png", width = 180, height = 73, dpi = 360)
