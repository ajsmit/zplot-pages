## Why two scales?

Try to follow the railway from Cape Town station to the southern suburbs. Now pick out the buildings on either side of Government Avenue. Those tasks need different amounts of detail. At 1:75,000 a building 10 m across occupies just 0.13 mm on paper. At 1:10,000 the same building occupies 1 mm.

On the regional map I want you to see how the mountains constrain the routes between the coast and the suburbs. In the City Bowl inset I want you to distinguish streets from individual buildings. We can make both maps from the same sources, with different selections and symbols for each scale. Compare the [national maps from swisstopo](https://www.swisstopo.admin.ch/en/map-content) to see how cartographers vary detail with scale.

{{figure:peninsula|Cape Town and Table Mountain at 1:75,000 with a 1:10,000 plan of the Company’s Garden. The stated scales apply to the A3 PDF at actual size.}}

The main frame measures 273 by 339 mm. Multiply by 75 m per millimetre to obtain a ground grid of 20,475 by 25,425 m. We’ll give the street plan 85 by 65 mm in the open water of Table Bay. Before using a similar arrangement for an oceanographic map, check which observations the inset would cover.

## Work from a clean directory

[Install the development version of zplot](../design.html#installation), then install the supporting packages once.

```r
install.packages(c("sf", "terra", "digest", "png"))
```

Download the [R script](../code/peninsula.R) and the [prepared data](../data/peninsula.zip) to an empty directory. Set your R working directory to that location. Keep the archive compressed. If you have an internet connection, the script can download the archive when you first run the example. After you save the archive alongside the script, the drawing works offline.

To draw the complete sheet now, run the following line. For a guided exercise, work through the code blocks in order instead. The blocks come from the downloadable script. An existing PDF or PNG with the same name may be replaced on export.

```r
source("peninsula.R")
```

{{code:input}}

`digest` compares the archive with the published SHA-256 checksum before we extract any files. A failed comparison can indicate a partial download or a different edition. Download the matching archive and script again before changing any checks.

The GeoPackage contains separate layers for regional and street detail. Look at the layer names and the distribution of road classes.

```r
st_layers(file.path(folder, "layers.gpkg"))
table(roads$kind, roads$zlevel)
st_bbox(read_map("blocks"))
```

The regional network includes 18,715 line features, including streams. A street can comprise many segments. The 320 building polygons in the inset may include several parts of one building. Neither row count estimates the number of streets or buildings in Cape Town.

## Check the elevations and coordinates

Both axes use metres in the World Geodetic System 1984 (WGS 84), Universal Transverse Mercator (UTM) zone 34 south. Its coordinate reference system (CRS) has the identifier EPSG:32734. A measured square of grid coordinates should remain square on the page. Grid north differs from true north by an angle that varies with position.

{{code:grid}}

The vertical units come from the [Mapzen elevation format](https://github.com/tilezen/joerd/blob/master/docs/formats.md). Assigning the unit marks the existing elevations as metres. A grid supplied in feet would need a numerical conversion before shading. Likewise, changing the CRS label of a layer leaves its coordinates unchanged. Use `st_transform()` for an actual change of vector coordinates.

```r
terra::ext(r)
terra::res(r)
terra::global(r, range, na.rm = TRUE)
```

The 819 columns extend from 249,300 to 269,775 m east. The 1,017 rows extend from 6,224,625 to 6,250,050 m north. These are the outer **cell edges**. The first cell centre lies 12.5 m inside the grid. The elevation range includes negative values. We’ll use a mapped shoreline to identify the sea. A zero contour would misclassify sections of the harbour.

## Draw light and height from one field

Look at the dark slope below the eastern end of the plateau. To determine how high the ground lies, follow the labelled contours. The grey tone shows the illumination of the slope under a chosen light direction. Slopes of equal height can face opposite directions and have quite different grey tones.

{{code:relief}}

`zplot()` takes the map coordinates and elevation grid directly from the GeoTIFF. It also accounts for the order of the rows. A second manual reversal would place features on the wrong side of the mountain.

The Gaussian filter has a standard deviation of 1.05 cells, or 26.25 m on the display grid. We use the smoothed field for both the contours and the hillshade. Smoothing can reduce peak elevations and shift a contour across a narrow ridge. Keep the original elevations for quantitative analysis. Where water and land require separate smoothing, use the `region` argument of [zsmooth()](../reference/zsmooth.html) with a grid aligned to the field.

The light comes from the north-west (315° clockwise from grid north) at an altitude of 44°. The 20 m contours follow the elevations. Every fifth contour has a stronger stroke and a curved label. The narrow white halo separates the numerals from adjacent lines on steep ground. The 120 mm repeat interval guides placement along long contours. Bends and nearby text can leave too little room for a label.

{{figure:cape-height|Illumination and elevation contours between Lion’s Head and Devil’s Peak. The horizontal and vertical axes show grid coordinates in metres.}}

**Try a different light direction.** In the call to `zrelief()`, add `azimuth = 135` and plot the result. Which mountain slopes become lighter? Trace the same 500 m contour in both drawings. The contour stays in place because its vertices come from elevation. Restore the north-west light for the next drawing.

## Separate the sea, rivers and land cover

{{code:coast}}

The shoreline and water polygon serve different purposes. With `zshore()`, each buffer follows the line and the colour stays within the water polygon. Reversing the direction of a line leaves the result unchanged. The map retains the separate coastline stroke, so you can place the stroke above land cover.

The pale coastal bands show distance from shore. The widest buffer extends 780 m into the sea. Intersecting each buffer with the ocean polygon confines the tint to the water. Each successive band adds a little white. For a map of measured water depths, omit the bands and use a depth scale with its units and vertical datum.

The last two digits of an eight-digit hexadecimal colour set opacity. In `#73997757`, the final `57` corresponds to 87/255, or about 34% opacity. The slope shading remains visible beneath the woodland tint. Compare the parks in the City Bowl with the forested slopes to the east.

{{figure:cape-coast|Mapped coastline, coastal tints, land cover, reservoirs, streams and large buildings over the same relief.}}

## Draw roads that join and railways that cross

{{code:network}}

`kind` identifies the class of route. `zlevel` gives its drawing order relative to the neighbouring lines. A bridge can cross a street without forming a junction. Where source data omit the level, the drawing alone cannot establish connectivity.

For each level, `znetwork()` first draws the outer road strokes. The narrower interiors then cover the seams at intersections. Motorways are 0.65 mm wide on the regional map. At the printed scale that width would correspond to 48.75 m on the grid. You cannot estimate carriageway width from the symbol. Cross-strokes distinguish rails from roads. The railway layer shows infrastructure, irrespective of current passenger services.

## Locate summits, stations and cableway terminals

{{code:symbols}}

Use the feature coordinates for the summit symbol. You can move a crowded name to one side without changing the location of the summit. Use `zterminals()` on the complete cable route. It joins segments even when the rows are out of sequence or the coordinates run in opposite directions. A disconnected route, a loop or a branch has no unique pair of terminals. A clipped route can end at the frame, so locate the stations before cropping.

{{figure:cape-city|Selected roads, railways and trails with summit and station symbols. The bounds match the preceding relief and coastal maps.}}

{{figure:landmarks|The twelve additional zsymbol() pictograms at two sizes. Symbol names appear below each pair.}}

## Place names without moving the features

A summit and a suburb pose different problems. A summit has a particular location. A suburb extends over an area, so its name can fit between transport routes. Distinguish the water with blue italic lettering. Reserve heavier type for the city and the mountain.

The placements below are specific to the Cape Town sheet. The small helper converts distances on the printed map to projected coordinates. At 1:75,000, 1 mm represents 75 m on the grid. Add the scaled offsets to the south-west corner. If you change the extent, use the new corner and scale or supply projected coordinates directly to `zmark()`.

{{code:names}}

The next symbols mark selected landmarks. The hospital and museum symbols represent locations within or near large sites. For surveying or precise access information, use the relevant site data.

{{code:landmarks}}

The sheet reserves space around centred text when it places the contour labels. It still needs a visual check for names that touch each other, a station or the frame. If a name covers a symbol, move the name. If the same group of names overlaps in several proofs, consider a larger-scale inset.

## Give the City Bowl a separate scale

{{code:detail}}

The inset spans 850 by 650 m. At 1:10,000 you can distinguish the buildings along Queen Victoria Street and the paths through the garden. A plan of the same area cut from the overview would lack many of the building outlines. The `blocks` and `streets` layers retain local detail.

{{figure:cape-plan|Building outlines and streets around the Company’s Garden. The museum symbol marks the Iziko South African Museum.}}

A named fraction such as `"Long Street" = .5` places the name halfway along the longest visible, connected part of the street. The count starts at the western end of a mainly east–west line, or the southern end of a mainly north–south line. The lettering follows the local direction of the street. Try moving a label away from a junction by changing only its fraction.

**Move the inset to a new area.** Choose a new rectangle in projected metres. Obtain local buildings and streets covering the new bounds, then check the street names with `unique(streets$name)` after loading the replacement layer as `streets`. The detailed layers in the download cover the City Bowl. Changing the bounds alone cannot supply buildings elsewhere.

You can reproduce the intermediate views at the same bounds. These windows show enlarged drawings for inspection. Use the final PDF to assess size on paper.

{{code:proofs}}

## Which buildings fit on paper?

Imagine printing the same neighbourhood on two maps. A building covering 100 m² occupies 1 mm² at 1:10,000. At 1:75,000 a building must cover 5,625 m² to occupy the same area on paper. We can inspect the consequences of that choice before removing a single building from the original dataset.

{{code:scale}}

{{figure:cape-scale|The same City Bowl extent with a minimum building area of 1 mm² at the two stated scales. Both views are enlarged to the same size for comparison.}}

At the larger scale, 288 of the 320 buildings qualify. Only three meet the regional threshold. We keep all 320 in the published inset because the pattern of small buildings along each street helps to distinguish individual blocks.

The column `reason` in `attr(kept, "selection")` distinguishes small features from features beyond the frame. The area test uses the complete geometry supplied to the function. If you crop the polygons first, the remaining area can be much smaller. To retain an important small building, supply its identifier in `protect` and specify the identifier column with `id`. The original OpenStreetMap identifiers are available in the R reconstruction below.

**Try another area threshold.** Set `min_mm2 = 0.25` and compare the two drawings. A long narrow building may pass an area test even when its short side is too narrow to draw at the chosen line width. Examine the result at the final print scale.

## Mark a site locally

Use a public landmark to practise the coordinate check. The demonstration below marks the museum on a separate copy of the overview. Replace the easting and northing with your verified site coordinates for a personal copy.

```r
site <- st_as_sf(data.frame(E = 261048, N = 6242719),
                 coords = c("E", "N"), crs = 32734)
xy <- st_coordinates(st_transform(site, st_crs(roads)))
pin <- function(panel, xy) {
  panel |>
    zmark(xy[1, 1], xy[1, 2], size = 4, width = .45,
          colour = "white", fill = "#B72E17") |>
    zmark(xy[1, 1], xy[1, 2], size = 1.35, colour = "white")
}
selected <- pin(p, xy)
```

For longitude and latitude, create the point with `coords = c("longitude", "latitude")` and `crs = 4326`. Transform the point before adding the mark. A postal address point can lie at the street frontage. Confirm the location against the building footprint and adjacent street numbers.

To show the same site twice, first check that the point falls inside both frames. Use `pin(detail, xy)` for the second map. Give the personal PDF a different name and keep its coordinates, script and images outside the public example directory.

## Assemble the A3 sheet

{{code:sheet}}

The sheet has one main map. The inset has the role `detail` and its host is `map`. Inspect the relationship with `zdescribe(art)`. The box starts 9 mm from the left and 255 mm above the bottom of the main map. The four values give the left margin, bottom margin, width and height in millimetres. Leave another 9 mm above the inset for its heading.

The marginal ticks are 5,000 m apart. The lower scale bar belongs to the main map. The header of the inset gives its separate scale. You can move the inset by changing the first two values of `box` without moving the streets or changing their scale.

## Export and check a paper proof

{{code:export}}

Use the PDF for print. The relief is a 600 dpi raster. The street lines, contour paths, symbols and type remain vector graphics. The 185 dpi PNG gives a smaller screen copy. For a full-resolution PNG set `dpi = 600` in the second call.

Print at actual size on A3 paper. The main frame should measure 273 by 339 mm. Use a ruler to check that two adjacent 5 km ticks are 66.7 mm apart and that the inset is 85 mm wide. If both measurements are too small by the same proportion, check whether the printer has reduced the page to fit the printable area.

| Symptom | Check |
| --- | --- |
| The hillshade appears upside down. | Check northing order, then light direction. Compare Lion’s Head with the coastline. |
| The streets fall outside the map. | Check the CRS and units of each layer before transforming coordinates. |
| A street name is absent. | Inspect spelling, the bounds and the length of each connected segment. |
| Labels touch on another computer. | Check the installed typeface and compare the exported PDF at print size. |
| A smaller page rejects the requested scale. | Increase the denominator or reduce the geographic extent. Reconsider the inset size and its location. |

**Exercise.** How much room would the same region need at 1:100,000? Divide both grid dimensions by 100 m per millimetre. The frame becomes 204.75 by 254.25 mm. The original inset would start above the upper edge. Choose a new position and consider whether a separate street plan would preserve more of the regional map.

## Rebuild the input layers from source

The [R reconstruction and checksums](../data/cape-preparation.zip) reproduce the terrain and prepare a second edition of the vector layers. Use a fresh directory with `rebuild.R`, `snapshot.sha256` and [peninsula.R](../code/peninsula.R). The regional import requires the OpenStreetMap driver in GDAL, the geographic data library used by sf. You can check availability with `"OSM" %in% sf::st_drivers()$name`.

Run `source("rebuild.R")` once. The first run retrieves all missing source files. A file with a different checksum stops the calculation. This is likely when BBBike publishes a newer street extract. Keep the original downloads for later work. To redraw from the prepared archive at the top of the lesson, leave the environment variable `ZPLOT_CAPE_DATA` unset.

{{code:rebuild}}

For the reconstructed edition, run the following in the same directory. Save the earlier PDF and PNG elsewhere if you intend to compare both editions.

```r
Sys.setenv(ZPLOT_CAPE_DATA = normalizePath("cape-r"))
source("peninsula.R")
Sys.unsetenv("ZPLOT_CAPE_DATA")
zmap_sources(art)[, c("view", "layer", "file", "crs")]
```

The source records distinguish the main map from the inset. Each record describes an input file used by the field or a recorded layer. A manually placed symbol has no file record. Check the feature identifiers in the underlying data when working with individual sites. Preserve the input files and the metadata alongside your figure.

* **Terrain.** The twenty [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) span columns 2255–2258 and rows 2457–2461 at zoom 12. Each Terrarium pixel encodes metres as `256 * red + green + blue / 256 - 32768`. Join the tiles in row order before reprojection to avoid interpolating independently along tile edges. Cubic resampling gives 25 m display cells. This spacing does not increase the resolution of the source survey. Global terrain data courtesy of the US Geological Survey.
* **Shoreline.** The [BBBike Cape Town extract](https://download.bbbike.org/osm/bbbike/CapeTown/) records an OpenStreetMap snapshot from 12 December 2026. Project the source lines, clip with a 500 m margin, close the coast against the outer boundary and select the polygon containing an offshore point. Check the harbour, islands and enclosed reservoirs. A gap in the coastline can join water to land.
* **Generalisation.** The main map uses a 2 m simplification tolerance for the road and railway lines. It retains buildings larger than 6,000 m² and named trails longer than 200 m. The City Bowl uses the original street geometry and individual buildings. These choices depend on the scale and the purpose of the map.
* **Reproducibility.** Compare the 21 input checksums before interpreting any changes. A newer extract can change a road, a building or the available labels. For the published edition, use the archived GeoTIFF and GeoPackage. The vector data are © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). The derived database is available under the [Open Database Licence](https://opendatacommons.org/licenses/odbl/1-0/).

## Compare the two editions

I compared the R reconstruction with the original GeoTIFF and GeoPackage using the same 21 input files. The largest absolute elevation difference across the 819 by 1,017 grid was less than 0.000008 m. This measures numerical agreement between two calculations. It gives no estimate of the accuracy of elevations on Table Mountain.

| Layer | Archived features | R reconstruction |
| --- | ---: | ---: |
| Ocean | 1 | 1 |
| Shoreline | 94 | 94 |
| Named sites | 225 | 225 |
| Land cover | 1,520 | 1,513 |
| Inset buildings | 320 | 320 |
| Regional buildings | 178 | 177 |
| Inset streets | 177 | 177 |
| Regional network | 18,715 | 18,715 |
| Selected trails | 238 | 238 |

Equal counts can conceal differences in geometry or attributes. The combined regional line lengths differed by less than a millimetre. Six sections tagged as passages through buildings (`tunnel=building_passage`) draw one level below the surrounding roads in the R edition. The drawing order describes the crossing. A passage through a building can lie at ground level. Inspect the `tunnel` and `layer` columns before using the network to interpret crossings.

The polygon differences deserve a closer look. A minimum area applied after clipping can remove small pieces along the frame. An OpenStreetMap way can also have its own tags and form part of a larger polygon. The stadium at Green Point illustrates the problem. Its outer way has a stadium tag and also belongs to a building relation. The reconstructed land layer lacks the separate stadium feature present in the archive. GDAL reported 11 unclosed rings in the wider city extract. All retained geometries passed the validity check, but that check cannot establish whether every feature survived conversion.

On one Mac the R preparation took 58 seconds including the downloads and 14 seconds with the same files available locally. These are single runs, excluding the drawing step. The map remains reproducible from the prepared archive if the online sources change.

The same procedure transfers to a mountain catchment or an estuary. Choose the terrain source and horizontal reference system for the new region. Set the scale before choosing the features. A map of flood exposure needs different information from a street plan, even when both use the same relief.

## What happens when the water is inside the shoreline?

[Download the two shoreline exercises](../data/prepare/water.R) and run `source("water.R")` in a directory with [peninsula.zip](../data/peninsula.zip). The first run may download the Natural Earth coastline. Once the coastline is cached, you can set `download = FALSE` in the script. Both sheets use the same physical frame of 272 by 168 mm.

### The Cyclades

{{figure:cyclades|Paros, Antiparos and Naxos in the Aegean Sea. Successive coastal tints extend from 120 m to 4.4 km from the Natural Earth shoreline.}}

The point between Paros and Naxos lies in the sea. With this point as the seed, `zwater()` returns the connected water around the islands. The code checks three inland points against the resulting polygon. Move the seed into Paros and repeat the test. Which point now falls inside the selected polygon?

The [Cyclades sheet](../print/cyclades.pdf) enlarges a generalised coastline from Natural Earth. Small bays and islets can be absent at this source scale. Choose a regional shoreline survey for detailed coastal analysis.

### The reservoirs on Table Mountain

{{figure:reservoirs|Woodhead and Hely-Hutchinson reservoirs. The blue bands extend from 6 to 80 m inside each shoreline. Brown lines show land elevation at 20 m intervals.}}

Each reservoir needs a point of its own. A polygon centroid can fall outside a concave shoreline, so the script uses `st_point_on_surface()` to obtain an interior point. It then reconstructs each water polygon from the bank and checks its area against the original to within 0.01 m². The tolerance describes the calculation. The mapped shoreline can differ from the water margin on a particular day.

Compare the [reservoir sheet](../print/reservoirs.pdf) with the map of the Cyclades. In both cases, colour changes with distance from the mapped edge. Estimating water depth would require bathymetric measurements. Bilinear interpolation softens the relief on the enlarged reservoir map, while the elevation data retain the spatial detail of the original grid.
