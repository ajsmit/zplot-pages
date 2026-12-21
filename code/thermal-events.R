# zplot version 2.1.0.9034
# Marine heatwaves off Western Australia
# When was the sea warmer than its seasonal threshold, and how intense was each
# event? We find the events with heatwaveR and draw the result with zplot.

# Load the packages
library(heatwaveR)
library(zplot)

# Calculate the seasonal mean and the threshold for each day of the year
climatology <- ts2clm(sst_WA, climatologyPeriod = c("1982-01-01", "2011-12-31"))

# Find the marine heatwaves
events <- zevents(detect_event(climatology))

# Daily temperatures during the summer of 2010/2011
daily <- zflame(
  events,
  window = as.Date(c("2010-11-01", "2011-05-01")),
  title = "a    Daily sea surface temperature"
)

# The peak intensity of every event in the record
peaks <- zlolli(
  events,
  label = "Peak intensity (°C)",
  title = "b    Events by peak date"
)

# Place the panels below each other
fig <- zfigure(
  daily, peaks,
  font = 9,
  title = "Marine heatwaves off Western Australia",
  subtitle = "Daily observations in black, seasonal mean in blue and threshold in dashes",
  caption = paste(
    "Red shading marks event exceedances. Pale shading marks other excursions.",
    "The three largest peaks appear in red. Source: heatwaveR sst_WA, 1982 to 2011 baseline."
  )
)

# Save the figure (width and height in mm)
zsave(fig, "thermal-events.png", width = 180, height = 158, dpi = 190)
