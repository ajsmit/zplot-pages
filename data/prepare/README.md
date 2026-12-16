# Rebuild the Cape Town layers in R

Use zplot 2.1.0.9003, sf with the GDAL OSM driver, terra, digest and png. Download the [drawing script](https://ajsmit.github.io/zplot-pages/code/peninsula.R) and save the script beside rebuild.R and snapshot.sha256 in an empty directory. Allow space for the city extract, the temporary GeoPackage and the prepared data. The temporary file for this city can exceed 150 MB.

Run the following commands in that directory.

```r
source("rebuild.R")
Sys.setenv(ZPLOT_CAPE_DATA = normalizePath("cape-r"))
source("peninsula.R")
Sys.unsetenv("ZPLOT_CAPE_DATA")
```

The script downloads missing terrain tiles and a regional OpenStreetMap extract. It checks the SHA-256 digests against the 16 December 2026 downloads. BBBike updates the extract regularly. A different edition will stop the reconstruction. Keep the changed file separate for comparison. For the reference map, use the [prepared layers](https://ajsmit.github.io/zplot-pages/data/peninsula.zip) alongside peninsula.R with ZPLOT_CAPE_DATA unset.

To repeat the reconstruction offline, copy tiles, city.osm.pbf and both preparation files to a fresh directory. Set download = FALSE in the elevation call for a strict cache check. The output directory cape-r contains the GeoTIFF, the GeoPackage and source records for the tiles and city extract.

The [workshop](https://ajsmit.github.io/zplot-pages/tutorials/cape-town.html) compares the R result with the earlier archive. Counts differ for some polygon layers and tunnel classifications. Inspect the geometry around holes, bridges and the edge of the frame before using a new extract.

Global terrain data courtesy of the US Geological Survey via [Mapzen](https://registry.opendata.aws/terrain-tiles/). Urban and coastal geometry © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) via [BBBike](https://download.bbbike.org/osm/bbbike/CapeTown/). The derived vector database uses the [Open Database Licence](https://opendatacommons.org/licenses/odbl/1-0/).
