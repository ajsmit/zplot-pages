# zplot version 2.1.0.9013
# One heatwave on a map and through time
# Where and when did the strongest heatwave occur? The left column shows the
# event. The right column shows a period without any observations.

# Load the packages
library(tidyverse)
library(heatwaveR)
library(zplot)

# Find the marine heatwaves off Western Australia
climatology <- ts2clm(sst_WA, climatologyPeriod = c("1982-01-01", "2011-12-31"))
heatwaves <- detect_event(climatology)

# Add the site to the table of events and to the daily temperatures
events <- heatwaves$event |>
  mutate(site = "Western Australia", depth = 0, lon = 112.625, lat = -29.375)
daily <- heatwaves$climatology |>
  mutate(site = "Western Australia", depth = 0)

# Find the event with the highest peak intensity
strongest <- slice_max(events, intensity_max)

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

# Use the scientific style and place the two views side by side
fig <- zmosaic(
  zstyle(event, "scientific"),
  zstyle(no_data, "scientific"),
  ncol = 2
)

# Save the figure (width and height in mm)
zsave(fig, "linked-scientific.png", width = 170, height = 183, dpi = 210)
