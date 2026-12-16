# Cape Town and Table Mountain

[Download the data](peninsula.zip) and place the archive alongside [the R example](../code/peninsula.R) to draw the [A3 sheet](../print/peninsula.pdf) offline. The script checks the archive before extraction.

## Relief

The elevation grid uses [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/), with global terrain data courtesy of the US Geological Survey. The source consists of twenty Terrarium tiles at zoom 12 (columns 2255 to 2258, rows 2457 to 2461), accessed on 16 December 2026. The GeoTIFF contains elevations in metres. Cubic resampling supplied the 25 m display grid in WGS 84 / UTM zone 34S (EPSG:32734). The finer spacing adds no new information about terrain. The script smooths the elevations before shading and contouring.

## Streets and land cover

© [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The GeoPackage is a derived database under the [Open Database Licence 1.0](https://opendatacommons.org/licenses/odbl/1-0/). The source was the [BBBike Cape Town extract](https://download.bbbike.org/osm/bbbike/CapeTown/) obtained on 16 December 2026.

The regional map omits service streets, small buildings and most unnamed paths. Road and rail centrelines have a simplification tolerance of 2 m. The inset retains the original street geometry and individual building outlines in the City Bowl. The R script specifies the selected landmark positions and places the regional names by hand. The scale bar measures distances on the projected grid.

## Reconstruct the map in R

[Download the R procedure and source checksums](cape-preparation.zip). The [workshop](../tutorials/cape-town.html) compares the original and reconstructed layers. The Python scripts in the prepare directory document the earlier preparation of the archived GeoPackage.
