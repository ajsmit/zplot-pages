# zplot version 2.1.0.9036
# A heatwave in shades of grey
# The same event as in the previous figure, for a journal that prints in black and
# white. Only the colour mode changes.

# Load the packages
library(heatwaveR)
library(zplot)

# Prepare the data (base R)
# Find the marine heatwaves off Western Australia
climatology <- ts2clm(sst_WA, climatologyPeriod = c("1982-01-01", "2011-12-31"))
heatwaves <- detect_event(climatology)

# Add the site to the table of events and to the daily temperatures
events <- heatwaves$event
events$site <- "Western Australia"
events$depth <- 0
events$lon <- 112.625
events$lat <- -29.375
daily <- heatwaves$climatology
daily$site <- "Western Australia"
daily$depth <- 0

# Find the event with the highest peak intensity
strongest <- events[events$intensity_max == max(events$intensity_max), ]

# Draw the figure (zplot)
# An empty map of the region (west, east, south and north)
map <- zbasemap(
  projection = "mercator",
  extent = c(107, 119, -33, -26),
  graticule = FALSE
)

# A function that draws the event within a range of dates
draw_event <- function(window = NULL) {
  zevent_view(
    map, events, daily,
    site = "Western Australia",
    depth = 0,
    event_no = strongest$event_no,
    window = window
  )
}

# The whole record, and two months before the measurements began
event <- draw_event()
no_data <- draw_event(as.Date(c("1979-01-01", "1979-02-28")))

# Place the two views side by side.
fig <- zlayout(event, no_data, ncol = 2)

# Save the figure (width and height in mm)
zsave(fig, "linked-monochrome.png",
  width = 170, height = 183, dpi = 210,
  output = zoutput(colour = "monochrome")
)
