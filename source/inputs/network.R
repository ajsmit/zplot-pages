# Prepare the data (base R)
# Simulate a road in OpenStreetMap XML. The positions are illustrative.
file <- tempfile(fileext = ".osm")
writeLines(c(
  '<osm version="0.6" generator="zplot">',
  '<node id="1" lat="-33.96" lon="18.37"/>',
  '<node id="2" lat="-33.95" lon="18.38"/>',
  '<node id="3" lat="-33.96" lon="18.39"/>',
  '<way id="4"><nd ref="1"/><nd ref="2"/><nd ref="3"/>',
  '<tag k="highway" v="secondary"/></way></osm>'
), file)

# Select the map data (zplot)
layers <- zosm(file, c(255000, 265000, 6235000, 6245000),
               "EPSG:32734", buffer = 500)
