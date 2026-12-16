## Where is the coastline?

Follow the dark outline of western Madagascar. The pale yellow band continues offshore across shallow water. The outline comes from [Natural Earth](https://www.naturalearthdata.com/) at 1:50 million, while the colour scale follows heights above and below the EGM2008 geoid. The two sources differ in resolution. Use the grid to compare heights, with the coastline as a separate reference.

The preparation script resamples the [NOAA ETOPO 2022 surface](https://doi.org/10.25921/fd45-gt74) to a 2 km Equal Earth grid centred on 17°E. If your GIS needs the projection separately, save the [coordinate file](../data/channel.tif.aux.xml) alongside the TIFF. The plotting script checks the downloaded grid and uses terra, sf and digest.

## What changes when the light moves?

Try setting the first azimuth to 118° and compare the slopes south of the Comoros. To distinguish a bright reflection from a change in height, set `gloss = 0` and draw a second copy. The two main lights cast shadows on the seabed as if the sea were absent. The third lights slopes facing south.

For a comparison with the lights fixed, use the [slider over the Ethiopian Highlands](rift.html#rift-compare).
