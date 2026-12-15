## Start with R

From a local checkout, run `R CMD INSTALL .` with Rcpp and an R development toolchain installed. With access to the private repository you can also install from GitHub.

```r
remotes::install_github("ajsmit/zplot", ref = "v1.0.0", upgrade = "never")
library(zplot)

zplot(volcano, contours = c(120, 150, 180), cmap = "forest",
      label = "Elevation (m)")
```

In an ordinary matrix, columns run along the horizontal axis. Row one appears at the bottom. Supply a named list of coordinate vectors in array order to set the cell centres.

```r
sites <- zplot(iris, "Sepal.Length", "Petal.Length", group = "Species",
               xlab = "Sepal length (cm)", ylab = "Petal length (cm)")
sites
```

Data frames give a scatter plot by default. Use `type = "line"` to connect observations in row order. Missing measurements interrupt a line.

![Iris dimensions by species and a daily ozone series with gaps](img/observations.png)

## What changed in 1.0.0

See the [design notes](design.html) for the comparison with other plotting libraries.

### Distributions, relationships and grouped records

![Iris petal lengths by species, a linear fit, central intervals and mean sepal width by petal dimensions](img/distributions.png)

```r
a <- zempirical(iris$Petal.Length, group = iris$Species, rug = TRUE)
b <- zfit(iris$Petal.Length, iris$Petal.Width, interval = "prediction")
c <- zhalfeye(iris$Petal.Length)
zsave(zlayout(c("AA", "BC"), A = a, B = b, C = c),
      "iris.pdf", width = 180, height = 155)
```

By default, each empirical curve reaches one. Use `pooled = TRUE` when a group's share of the total sample weight is part of the comparison. The fitted line uses ordinary least squares. Choose `"confidence"` for the interval around the estimated mean, or `"prediction"` for an individual observation under the model assumptions.

`zjoint()` uses the same complete pairs for both marginal histograms and the scatter plot. In `zpairs()` each scatter plot uses the complete pairs for the two variables shown. For grouped records `zfacet()` preserves unused factor levels. Use `zreduce()` to retain counts with a gridded mean or sum, and `zcluster()` to keep the source indices of a reordered matrix.

### Compare a sequence of fields

![Simulated rainfall with a fixed scale. Stippling marks daily totals above 60 mm.](img/rain.png)

A function can select a single date from a NetCDF file or delayed rzarr variable at each call. The first pass checks the grid and determines the common colour range. Keep the source unchanged until export finishes. To show a missing day, supply a field of missing values on the same grid.

```r
file <- rzarr::zarr_example_netcdf("profiles")
month <- function(i) {
    zplot(file, variable = "temperature", index = list(depth = 1, time = i),
          label = "Temperature (K)", cmap = "thermal")
}
dates <- vapply(1:12, function(i) as.character(month(i)$selection$time), character(1))
movie <- zmovie(month, dates, title = "NOAA GODAS")
zstill(movie, 3)
zanimate(movie, "godas.png", fps = 3)
```

Animated PNG export uses ragg and digest. A viewer without animation support shows the first frame. For changing limits or a moving grid request `rescale = TRUE` or `moving = TRUE` in `zmovie()`. Both choices appear on the figure. For nonlinear colours, use `znorm()` on each panel before building a movie. Choose positive observations and limits for logarithmic scales. Interpolation uses the original units.

### Inspect terrain and subsurface data

![Draped and wireframe views of Maunga Whau, simulated grade slices, blocks, an isosurface and sample points with two boreholes](img/scenes.png)

```r
terrain <- zsurface(volcano, x = 10 * seq_len(ncol(volcano)),
                    y = 10 * seq_len(nrow(volcano)), label = "Elevation (m)")
terrain <- zcamera(terrain, azimuth = 180, elevation = 90)
zpick(terrain, .5, .5)
```

Use projected coordinates and the same distance unit for all axes. A surface takes a matrix in y, x order. The colour variable can differ from the height. A volume takes an array in y, x, z order with increasing coordinates. By default the third coordinate increases downwards. For elevations use `down = FALSE`. Select a region before constructing triangles. The block view accepts up to 200,000 occupied cells.

The renderer compares depths at each pixel. A pick returns the front surface at a position in the square image, measured from the lower left. Optional lighting changes the brightness of a face, so leave lighting off when matching colours to values. The [gallery script](code/gallery09.R) shows how to add surveyed paths to a point cloud.

### Compare distances on a projected map

![Geodesic across the Pacific and 850 km circles at five latitudes](img/routes.png)

```r
zbasemap() |>
    zcircle(179, 65, radius = 850) |>
    zroute(c(144, -122), c(36, 48), colour = "#BA4820", width = .6)
```

With geosphere installed, `zroute()` joins consecutive longitude and latitude pairs by the shortest path on the WGS84 ellipsoid. The equal-distance circles in the [gallery](code/gallery09.R) show how the projection changes local shape.

## Inspect a cell and follow a transect

![A simulated temperature field with linked time series, depth profile and transect](img/explorer.png)

A click in `zstudio()` selects a cell. Its time series and depth profile appear beneath the map. Focus the map and use the arrow keys to inspect neighbouring cells. Choose **Add transect vertex** and click along a route to plot the sampled field against distance.

The [working example](code/explorer.R) uses simulated temperatures. Run `source("code/explorer.R")` from the website checkout, then run `print(zstudio(example_session))` with sf and Shiny installed. You can make the same selections in a script without Shiny.

```r
library(zplot)
cube <- array(1:240, c(4, 6, 10))
field <- zplot(cube[, , 1], label = "Abundance")
s <- zexplore(field, series = cube, time = 2001:2010,
              source = "Simulated counts")
s <- zaction(s, "vertex", x = 1, y = 2)
s <- zaction(s, "vertex", x = 5, y = 3)
s$inspection
zsave(zviews(s), "section.pdf", width = 190, height = 145)
```

Choose **Select region** and click two opposite corners. The linked charts show means for cells whose centres fall within the rectangle. Supply an aligned matrix of cell areas as `weights` in `zexplore()` to calculate area-weighted means. Each time or depth uses the available measurements with positive weights.

```r
region <- zaction(s, "brush", x = c(2, 4), y = c(1, 3))
region$region$series  # Mean, contributing cells and total weight by year
zviews(region)
```

Supply the series and profile arrays in increasing y and x order, followed by time or depth. For a large NetCDF or Zarr store, select the region before loading the linked arrays. The inspector reports the value in the selected cell even when the display interpolates between centres. For processed fields supply aligned source values with `raw` and missing data explanations with `reasons`. A sampled field without the original values has an unknown source value.

For an ocean temperature field, run `source("code/linked-godas.R")` with rzarr, ncdf4, sf and ragg installed. The [GODAS example](code/linked-godas.R) compares the same selection in NetCDF and delayed Zarr 2 and 3 arrays. The map and transect show January 2020 at 5 m. The time series covers 12 months and the profile uses 25 depths.

**R and data** saves the arrays, source references, projection and edited style with an R script. Extract the archive and run `Rscript --vanilla replay.R` inside the extracted directory. Install zplot and any optional packages used by your map before working offline. The archive includes measurements, so check permissions before sharing. **Style** saves only the layer, contour and label changes. Apply a style to a map with matching names and compatible units.

```r
s <- readRDS("source.rds")  # Start from the original session in the archive.
for (cmd in readRDS("style.rds")) {
    s <- do.call(zaction, c(list(s), cmd))
}
```

## Scripts and figure extensions

Use character column names, including spaces and units. From 0.7.0, duplicate column names cause an error. Give ambiguous columns distinct names before plotting. A loop or function can call `print()` for the current device or pass a specific figure to `zsave()`. Each call to `zedit()` returns a revised object.

```r
measurements <- data.frame(day = 1:4, "Dry mass (g)" = c(3, 5, 4, 7),
                           check.names = FALSE)
draw_measure <- function(column) {
    zplot(measurements, "day", column, type = "line")
}
for (column in "Dry mass (g)") print(draw_measure(column))
```

Use `zcompose(data, draw)` for custom page layouts. The drawing function receives the data and resolution in dots per inch. Place panels in grid viewports with `zdraw()`. For a field, `bare = TRUE` allows a callback before contours (`underlay`) or after the final marks (`overlay`). Use `zproject()` to convert geographic coordinates to native map positions.

## Climate classes and sites

![Global climate classes with populated places and ten numbered cities](img/climate.png)

Use `zclasses()` to give each numeric code a fixed colour. The order of the key follows the supplied codes. A regional subset can use the whole key or just the classes present in the region. The original field remains available for masks. A code without a colour produces an error.

```r
cover <- matrix(c(0, 2, 0, 4, NA, 2), 2)
zplot(cover, label = "Land cover") |>
    zclasses(c(Water = "#709FBE", Grass = "#DFCE88", Forest = "#347862"),
             values = c(0, 2, 4))
```

The [global and southern African examples](code/land.R) use the 1991–2020 [Köppen–Geiger classification](https://doi.org/10.1038/s41597-023-02549-6) from the [Stanford data portal](https://data.naturalcapitalalliance.stanford.edu/dataset/sts-b04939b0df93eb3f4305a065933c66122a0edc6fa425b157b99aa7b4b4446d20). The world view samples the grid at 0.1°. The regional view uses the original 30 arc second cells. The red dots on the world map represent [Natural Earth populated places](https://www.naturalearthdata.com/downloads/10m-cultural-vectors/). The dots give locations only.

![Climate classes of southern Africa and selected cities](img/southern-africa.png)

![IUCN urban and industrial occurrence and climate classes](img/occurrence.png)

The [ecosystem example](code/occurrence.R) uses a separate occurrence raster. Red marks a five-arc-minute block with at least one mapped urban or industrial cell. Elsewhere the map shows the climate class at the block centre. The occurrence source gives no information about absence. The map adapts [Keith et al. (2020), T7.4](https://doi.org/10.5281/zenodo.4018314) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Labelled contours

```r
zplot(volcano, contours = seq(100, 190, 5), index_contours = seq(100, 180, 20),
      contour_colour = "#60361D", cmap = c("#D2E3CF", "#FFF8DC", "#F6C78B"),
      label = "Elevation (m)", xlab = "Grid column", ylab = "Grid row")
```

![Approximate elevations at Mount Eden with labelled index contours every 20 m and intermediate contours every 5 m](img/contours.png)

Choose `index_contours` from the levels in `contours`. The heavier lines receive labels automatically. Set `contour_width` and `index_width` to adjust the two line weights. To label all levels at the same weight, omit `index_contours` and use `contour_labels = TRUE`.

For custom text, supply a character vector in level order or a function such as `contour_labels = function(z) sprintf("%.1f m", z)`. Both forms override the automatic label selection. An empty string skips a level. Use `contour_size` for label size in points and `contour_colour` for one colour or a colour per level.

Labels follow the slope on the page after projection and leave a gap in the contour. Each continuous line receives at most one label by default. Use `zrelief(p, repeat_mm = 60)` to allow repeated labels on long contours. zplot skips positions where the line bends too sharply or nearby contours or labels leave too little space. Check the final figure at publication size, particularly near coastlines and graticules.

## Filled contours

Add `bands` to draw filled contours directly from a two-dimensional array or a selected NetCDF or Zarr field. Choose cut points in the units of the measurement.

```r
zplot(volcano, bands = seq(100, 180, 10), cmap = "forest",
      contours = seq(100, 180, 10), index_contours = c(120, 150, 180),
      label = "Elevation (m)")
```

![Two daily temperature maps with a shared interval key and labelled index contours](img/bands.png)

A value equal to a break belongs to the higher interval. With `bands = c(18, 20, 24)`, the first band covers values below 18 and the last covers values of 24 and above. The pointed ends of the key indicate open intervals. Each class occupies the same width on the key, even when the intervals differ in magnitude.

Use `zbands()` on an existing field to choose the number of bands, a fixed interval width or a colour for each class. With `share = TRUE`, zplot calculates automatic breaks across the panels and retains empty classes.

```r
hill <- zplot(volcano, label = "Elevation (m)", cmap = "forest")
zbands(hill, binwidth = 10)
zbands(hill, bins = 8, render = "raster")
zbands(hill, breaks = c(120, 150, 180),
       colours = c("#DDE9DC", "#A7CBA5", "#F6D595", "#AE6346"))
```

The optional isoband package traces the surface between grid centres. The outer values extend to the cell edges. A rectangle with a missing corner remains unfilled, so gaps can appear wider than on a native cell plot. Recorded breaks in time separate the surfaces. Overlay hatching or stippling to show a condition evaluated on the original cells. A cell boundary can differ from the interpolated contour position.

![A latitude–time section and a daily map with cross-hatching below 19 °C and stippling above 24 °C](img/band-masks.png)

PDF and SVG use vector polygons by default. Set `render = "raster"` in `zbands()` to reduce the size of complex vector files. This option uses ragg to draw the same polygons at the export resolution. Lines and text remain separate. Run [the OSTIA example](code/bands.R) to reproduce both figures.

## Two views of a Zarr array

The example uses the November 2019 sea surface temperature (SST) data distributed with rzarr. In the second panel, index 30 selects the grid column centred at 11.475°E. The vertical axis in both panels represents latitude.

```r
library(rzarr)
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

day <- zplot(sst, at = list(time = "2019-11-15"),
             title = "15 November", cmap = "thermal", contours = 20, contour_labels = TRUE)
section <- zplot(sst, x = "time", y = "lat", index = list(lon = 30),
                 title = "Along 11.475°E", cmap = "thermal", contours = 20, contour_labels = TRUE)
fig <- zfigure(day, section, ncol = 2, share = TRUE,
               title = "Angola–Benguela front")
fig
zsave(fig, "front.pdf", width = 210, height = 130)
```

![An OSTIA map and latitude–time section with a shared scale and the 20 degree Celsius isotherm](img/ocean.png)

Use `at` for exact coordinates and `index` for positions counted from one. The two ends of a range are inclusive. A longitude interval runs eastwards, so `c(350, 10)` crosses Greenwich. For a nearest site, use `at = list(lon = znear(11.48, 0.02))` to accept a longitude within 0.02°. A tie requires an explicit choice. You can pass a local Zarr directory and variable name directly, or supply a delayed calculation or a collected rzarr variable.

## Inspect a selection before plotting

```r
zinspect(sst)
plan <- zinspect(sst, index = list(lon = 30))
plan
plan$coords$time
```

`zinspect()` reads coordinates and metadata without loading the measurement array. For the [OSTIA section](code/time.R), the selection retains 30 days and 80 latitudes at one longitude. The 2,400 single-precision values occupy 9,600 bytes before compression. The estimate counts the rectangular reads, including skipped values within preview blocks. Storage chunks, coordinate arrays and delayed calculations may require additional memory and data transfers.

The result includes packing metadata, missing codes and the source and selected dimensions. For a previously selected rzarr view, the source dimensions describe the view. For packed integers with `_Unsigned` set to true, supply the file or store path and variable name directly. zplot removes missing codes and converts the selected integers to unsigned values before applying the scale and offset.

## Time gaps and display interpolation

A day without a record and a day with missing values have different meanings. With recorded time bounds, zplot leaves unsampled intervals blank and breaks lines and contours across gaps. When a series has a known sampling interval but lacks bounds, supply `time_step`. Use days for dates, seconds for date-times or the original offset units for numeric model time. A duration such as `as.difftime(6, units = "hours")` also works with date-times. Use explicit bounds for unequal durations. In the absence of either setting, field cells extend to the midpoint between successive observations.

```r
zplot(sst, index = list(lon = 30), time_step = 1,
      interpolate = "bilinear", cmap = "thermal",
      contours = 20, contour_labels = TRUE)
```

![Native and bilinear temperature displays with dates omitted from 11 to 13 November and missing measurements on 22 November](img/time.png)

The [worked example](code/time.R) deliberately removes three dates and sets one day of measurements to missing. The original OSTIA section has complete coverage.

`interpolate = "native"` is the default. For a continuous field, `"bilinear"` interpolates the measurements at display pixels before assigning colours. The original cell value is retained where a neighbouring measurement is missing. Interpolation stops at unsampled intervals and at the outermost centres. The selected array, colour limits, contours and masks remain unchanged. Keep native cells for class codes and test results.

## Stippling, hatching and cross-hatching

Use a function of the selected field to mark cells on a map or section. The [OSTIA example](code/patterns.R) uses two temperature thresholds. Each key describes the condition used to select cells.

```r
mark <- function(p) {
    warm <- zstipple(p, function(z) z >= 24, "24 °C or warmer",
                     spacing_mm = 1.8, diameter_mm = 0.42)
    zhatch(warm, function(z) z < 19, "Below 19 °C", colour = "white",
           spacing_mm = 2.1, width_mm = 0.18, angle = 45, alpha = 0.9)
}

day <- zplot(sst, at = list(time = "2019-11-15"), cmap = "thermal",
             limits = c(16, 28), contours = 21, contour_labels = TRUE)
section <- zplot(sst, index = list(lon = 30), cmap = "thermal",
                 limits = c(16, 28), contours = 21, contour_labels = TRUE)
zfigure(mark(day), mark(section), ncol = 2, share = TRUE)
```

![Stippling at or above 24 °C and hatching below 19 °C on an OSTIA map and latitude–time section](img/patterns.png)

Use `cross = TRUE` in `zhatch()` for perpendicular lines. Regularly spaced dots can miss a narrow patch. For a dot at the centre of each selected cell, use `placement = "cell"` in `zstipple()`. Marks are clipped to selected cells at the raster resolution. Check fine patterns at the intended print size and export resolution. PDF and SVG files retain the patterns in the field raster and draw contours and labels separately.

For statistical results, supply a logical array from your analysis and describe the test in the key. If `change` and `adjusted_p` have the same coordinates and you have verified a common coordinate reference system, use the following form.

```r
field <- zplot(change, coords = axes, cmap = "anomaly", limits = c(-2, 2))
zstipple(field, adjusted_p < 0.05, "Adjusted p < 0.05",
         coords = axes, assume_same_crs = TRUE)
```

For a NetCDF file or Zarr store, pass the path as `where` and the binary mask name as `variable`. Supply the mask selection with `at` or `index`. zplot checks cell centres and boundaries, axis metadata and shared fixed coordinates. Confirm `assume_same_crs = TRUE` only after checking any missing reference information. For an unlabelled logical matrix, `by_position = TRUE` confirms the order of `field$z`, with the smallest y coordinate in the first row.

Patterns appear in call order below the contours. Each mask preserves true, false and unknown values. Only true cells receive marks. Missing field values remain unmarked by default. To highlight missing measurements explicitly, use `zhatch(field, is.na, "Missing measurement", include_missing = TRUE)`.

## Compare dates, depths or ensemble members

```r
dates <- as.Date(c("2019-11-01", "2019-11-15", "2019-11-30"))
fig <- zpanels(sst, "time", dates, ncol = 3,
               at = list(lon = c(10.5, 13.5), lat = c(-18.5, -15.5)),
               titles = c("1 November", "15 November", "30 November"),
               cmap = "thermal", contours = 20, limits = c(16, 28))
fig
```

![Daily OSTIA sea surface temperature at the Angola–Benguela front on three dates in November 2019](img/sequence.png)

`zpanels()` preserves the requested order. Use `indices = c(3, 1)` in place of the dates to select the third and first positions. Panels share a scale by default. A date with entirely missing measurements keeps its place and uses the limits from the other panels. For separate scales use `share = FALSE`. Specify `limits` for an empty field with its own colour bar.

A map and a section may share a colour bar even though their axes differ. For separate fields, `zfigure(..., share = TRUE)` checks the measurement units independently of the colour bar title. Convert the values before combining kelvin and degrees Celsius. Use `units` to supply missing metadata, including `units = "1"` for dimensionless measurements. Use `assume_same_units = TRUE` only after checking unknown units.

For a cell-by-cell comparison, `zalign(reference, field)` checks the displayed grid and returns the second panel in the first panel’s axis order. The checks cover centres, edges, axis metadata, calendars and the source coordinate reference system. Supply the `crs` attribute for R arrays. If either reference system is missing, confirm a common system with `assume_same_crs = TRUE` after checking the sources. Verify the chosen dates, depths and other fixed coordinates separately.

## Work from a NetCDF file

The following selection leaves latitude and depth free. The vertical spacing follows the depth coordinates in the file. Depth increases downwards.

```r
nc <- rzarr::zarr_example_netcdf("profiles")
zplot(nc, variable = "temperature", index = list(time = 1, lon = 2),
      cmap = "tide", label = "Potential temperature (K)")
```

![January and July GODAS potential temperature sections at 13.5 degrees east](img/depth.png)

NetCDF access uses ncdf4. The example above uses rzarr to locate the example file. For your data, pass the path to a local NetCDF file.

## Pressure, depth and model calendars

![January and July air temperature on pressure surfaces along 30 degrees west](img/atmosphere.png)

The two sections use the [NOAA monthly air temperature file](https://psl.noaa.gov/thredds/dodsC/Datasets/ncep.reanalysis.derived/pressure/air.mon.ltm.1991-2020.nc.html). The longitude coordinate runs from 0° to 357.5°, so 330 selects 30°W. The file uses millibars, equivalent to hectopascals. The figure shows all pressure levels from the file. The plotted values can extend below the land surface over high terrain.

```r
zplot("air.mon.ltm.1991-2020.nc", variable = "air",
      at = list(lon = 330), index = list(time = 1),
      cmap = "thermal", contours = c(-60, -40, -20, 0),
      ylab = "Pressure (hPa)", label = "Air temperature (°C)")
```

Pressure and depth normally increase downwards. The Climate and Forecast (CF) attribute `positive` sets the direction when supplied. For a local NetCDF file or Zarr store, zplot uses coordinate attributes and the cell boundaries recorded in the file. For an R array, use `zcoord()` to describe each axis.

```r
level <- zcoord(c(1000, 850, 700), "hPa", "air_pressure",
                bounds = c(1050, 920, 810, 620))
day <- zcoord(c(0, 1, 2, 5), "days since 2001-02-28", calendar = "360_day")
field <- matrix(1:12, nrow = 3)
axes <- list(lev = level, t = day)

zplot(field, coords = axes)
zplot(field, coords = axes, at = list(t = "2001-02-30"))
```

In this illustrative model calendar, February has 30 days. The field preserves the three-day interval between 30 February and 3 March. The second call selects the profile on 30 February. Pass a store path or an unchanged lazy variable to retain the original Zarr coordinate attributes. Collected variables and derived fields can supply only the metadata retained by rzarr.

## Maps and exports

The default `aspect = "auto"` in `zplot()` adjusts the width of a degree of longitude by the cosine of the middle latitude of the visible map. This is the spherical [equidistant cylindrical approximation](https://proj.org/en/stable/operations/projections/eqc.html) with the standard parallel at the centre of the selected latitude range. A 4° by 4° window is square at the equator and half as wide as tall at 60° latitude. Selecting a new latitude range recalculates the scale. Resizing the page preserves the map’s proportions.

![A 100 km contour at the equator, 17°S and 60°N in windows of four degrees on each axis](img/aspect.png)

The [map and contour examples](code/aspect.R) use a spherical distance calculation and the elevation matrix supplied with R.

Use `aspect = "equal"` for equal lengths per degree. For broad regions or high latitudes choose an appropriate projection with `zmap()`. The projected coordinates determine the map’s proportions. Profiles and time sections use the available panel space.

Panel titles, axis labels and legends wrap to fit the available space. Use R expressions for mathematical notation, e.g. `ylab = expression(Delta*T~(degree*C))`. Panels in a row share space for headings and legends.

`zmap()` projects a field with longitude and latitude centres in degrees. Supply `source_crs` if a field uses a different geographic datum from WGS84 and lacks coordinate reference system metadata. Use dimensions named `lon` and `lat`, or `longitude` and `latitude`. For other dimension names, supply the CF standard names or units such as `degrees_east` and `degrees_north`. Projected maps use equal lengths per projected coordinate unit on both axes. The map uses the same projection for the field, contours, coastlines and graticule.

```r
lat <- seq(-89.5, 89.5)
lon <- seq(-179.5, 179.5)
values <- outer(lat, lon,
                function(lat, lon) cos(lat * pi/180) * sin(lon * pi/180))
world <- zmap(values,
              coords = list(lat = lat, lon = lon),
              projection = "robinson", cmap = "anomaly", label = "Example field")
zsave(world, "world.png", width = 180, height = 110, dpi = 300)
```

Use `"equalearth"`, `"robinson"` or `"mercator"` for a world map. Set `central_longitude = 180` to centre the Pacific. Mercator views stop at 85° north and south. The polar stereographic presets show latitudes poleward of 60° on a global grid, within the limits of the source cells.

![Southern Africa and the Southern Ocean in January on Lambert conformal conic and south polar stereographic maps](img/projections.png)

The [NOAA ERSST v5 example](code/projections.R) uses the same January climatology and colour scale in both panels. The white disc at the South Pole lies beyond the last cell edge at 89°S. Grey marks missing temperatures within the grid.

```r
# Reuse a global field with longitude and latitude centres in degrees.
regional <- zmap(world, projection = "lambert", extent = c(-6, 54, -57, -15))
polar <- zmap(world, projection = "south_polar", central_longitude = 20)
zfigure(regional, polar, ncol = 2, share = TRUE, assume_same_units = TRUE)
```

For regional maps, choose `"lambert"` for Lambert conformal conic or `"laea"` for Lambert azimuthal equal area. Both centre on the selected region by default. Set `standard_parallels` to choose the two latitudes of true scale for the conic projection. For another projection supply a projected EPSG code or a complete coordinate reference system.

Specify `extent` in the order west, east, south, north. A Pacific window can run from 150° to 210° with a central meridian of 180°. For a second crop in projected units, supply `projected_extent = c(xmin, xmax, ymin, ymax)`. Use the same projection parameters and projected limits to compare dates. Both crops affect the display. Use `at` or `index` to restrict the source read.

Use one column per longitude. On a complete 360° grid, contour tracing and bilinear display interpolation use neighbouring values across the join. Use `zcyclic()` before mapping to remove an identical endpoint column. `zinterrupt()` splits a global field into separate projected panels and `zmesh()` accepts two-dimensional corner coordinates.

| Operation | Packages |
| --- | --- |
| Draw panels, contour lines and PDF figures | R, grid and Rcpp |
| Fill contour bands | isoband, plus ragg for rasterised polygons |
| Read NetCDF | ncdf4 |
| Label and select model dates | CFtime (1.7.0 or later) |
| Read Zarr | [rzarr](https://ajsmit.github.io/rzarr-pages/) and jsonlite for encoded floating-point fill values in Zarr 3 |
| Project a map and draw the default coastline | sf and maps |
| Draw Natural Earth layers with `coast = FALSE` | sf and digest |
| Export PNG or TIFF | ragg |
| Export SVG | svglite |

Use `install.packages(c("CFtime", "isoband", "jsonlite", "ncdf4", "sf", "maps", "ragg", "svglite"))` for the optional CRAN packages. PDF and SVG preserve vector lines and labels over the raster field. Figure dimensions are in millimetres. Set `dpi` to control raster resolution.

## Reusable base maps

The package includes [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) land, coastlines, rivers, lakes and international land boundaries at 1:110 million. With sf and digest installed, you can draw a world map offline.

```r
world <- zbasemap(coast = FALSE, graticule = FALSE) |>
    zearth(layers = c("land", "rivers", "lakes", "borders", "coast"))
world
zmap_sources(world)[, c("layer", "scale", "version")]
```

For a regional map, choose 1:50 million or 1:10 million. Natural Earth includes more small islands at finer scales. The scientific grid keeps its original cells.

![Fiji across 180 degrees at three coastline scales](img/fiji.png)

Prepare a set of layers once with `zearth_data()`. Use `download = TRUE` on the first call to obtain missing archives. By default zplot checks the local files and stops if a required file is missing or differs from the recorded SHA-256 digest. Supply `cache` to choose a directory, or use the default from `tools::R_user_dir("zplot", "cache")`. Files remain available until you remove the archives. A saved map object includes the geometry and can be redrawn offline.

```r
land <- zearth_data(scale = 10, layers = c("land", "rivers", "lakes", "borders", "coast"),
                    download = TRUE)
zbasemap(projection = "mercator", extent = c(28, 39, -6, 4),
         coast = FALSE, graticule = FALSE) |>
    zearth(land, colours = c(land = "#F7F4E9", lakes = "#93CAD7")) |>
    zframe(style = "plain", interval = 1, label_interval = 2, grid = TRUE)
```

![Lake Victoria with surrounding rivers, lakes and international boundaries](img/victoria.png)

On a blank map, select water depths in metres to draw shaded bands. Natural Earth supplies [generalised bathymetry](https://www.naturalearthdata.com/downloads/10m-physical-vectors/10m-bathymetry/) at 1:10 million. The 200 m contour includes a coastal buffer. Use the original depth measurements for analysis.

```r
zbasemap(projection = "mercator", extent = c(14, 30, -39, -29),
         coast = FALSE, graticule = FALSE) |>
    zearth(scale = 10, depths = c(200, 1000, 3000, 5000), download = TRUE) |>
    zframe(interval = 1, label_interval = 2)
```

![Generalised depth bands around the Agulhas Bank](img/agulhas-bank.png)

The [base map examples](code/earth.R) include named towns and custom colours. Run `Rscript code/earth.R output --download` once to populate the local cache. Repeat with `Rscript code/earth.R output` for offline rendering.

## Coastlines, stations and map frames

![Missing observations in a simulated survey of the Gulf of California](img/layers.png)

Use `zmissing()` to cross-hatch missing observations on white. A logical `domain` restricts the pattern to selected cells. Measured zeroes keep their colour. Draw land above the pattern and add a survey track or stations with `zlayer()`. Each layer uses its declared coordinate reference system. The optional `site` column supplies names or numbers for points. The label placement checks other points and labels within the same layer.

```r
zmap(z, coords = list(lat = lat, lon = lon), projection = "mercator",
     coast = FALSE, graticule = FALSE) |>
    zmissing(label = "Missing observation") |>
    zlayer(land, label = "Land", fill = "#D4D2D0") |>
    zlayer(stations, source_crs = 4326, label = "Station") |>
    zframe(interval = .1, label_interval = .5)
```

The [survey and Australia script](code/layers.R) defines the inputs. Use `zframe(interval = 2, label_interval = 10, width_mm = 1.65)` for the Australian map. Divisions follow longitude and latitude on rectangular geographic, Mercator and equidistant cylindrical maps. Choose `style = "plain"` for a single outline. Split polygons that enclose a pole before drawing the layer.

![January sea surface temperature around Australia with two-degree frame divisions](img/frame.png)

## Detailed maps on A4

![Cyclonic and anticyclonic daily paths longer than 365 days](img/eddies.png)

Start with `zbasemap()` to draw a projected map without a raster. The [eddy example](code/eddies.R) uses the [AVISO+ META4.0 delayed-time atlas](https://doi.org/10.24400/527896/a01-2026.001). Each line follows a continuous daily sequence within a network segment. The two maps together fit a width of 180 mm. The PDF retains the paths and coastline as vectors.

```r
pair <- zfigure(a, b, ncol = 2, font = 8)
zsave(pair, "paths.pdf", width = 180, height = 73)
```

![Six simulated coastal fields with the same coastline and rivers](img/coast.png)

For [matched coastal panels](code/coast.R), use `key = "right"` in `zmap()` to place a continuous scale beside each map. Set `sides` in `zframe()` to label only the outer edges. Each panel uses the same geographic extent.

## How data become pixels

zplot selects the requested window before loading measurements. Each panel can retain up to 20 million cells by default. The `block_cells` argument limits the size of each rectangular read, with a default of one million values. The output, coordinate vectors, storage chunks and any calculations performed by the source also require memory.

For a quick preview, use `sample = c(lon = 800, lat = 400)`. On each named axis zplot groups consecutive cells and samples the middle observation, choosing the lower coordinate when two cells are central. The resulting cells span the original outer edges. The preview uses the sampled values for contours and automatic colour limits. Narrow features and extreme values can disappear. Inspect the field at native resolution before drawing conclusions.

C++ maps each display pixel centre to a source cell. Explicit bounds must enclose each centre. Adjacent spatial cells share an edge. Time intervals may have gaps. When bounds are absent, boundaries fall midway between neighbouring centres. End cells then extend by half the nearest interval. A narrow feature can disappear at low output resolution. Contours use the selected source grid before display sampling.

For common Gregorian time axes, zplot converts days, hours, minutes or seconds since a reference date into dates or times. CFtime provides dates for `360_day`, `365_day` (`noleap`) and `366_day` (`all_leap`) calendars. Use positional indices when the calendar or time units are unfamiliar.

Check units before sharing a colour bar, especially after arithmetic. The gallery uses ranges chosen for each variable. Four built-in palettes are available, namely `thermal`, `tide`, `forest` and `anomaly`. For asymmetric anomaly limits, use `zscale(p, midpoint = 0)` to centre the palette on zero.

## Working with a field

Display interpolation changes the colours between observations. The native values still determine the contours and pattern masks. Choose `interpolate = "nearest"`, `"bilinear"` or `"cubic"` in `zplot()`. The bounded cubic method uses neighbouring slopes and falls back to linear interpolation across the longitude join. Classes accept native or nearest-centre display.

Use `zsmooth()` to change the measurements used for drawing and `zregrid()` to change the grid. Both return a new panel. The original panel remains available for comparison.

```r
library(zplot)
field <- zplot(volcano, label = "Elevation (m)", units = "m",
               cmap = "forest", contours = seq(100, 190, 10),
               index_contours = c(120, 150, 180))
filtered <- zsmooth(field, width = 1.2, method = "gaussian")
coarse <- zregrid(field, x = seq(2, 59, 3), y = seq(2, 86, 3),
                  method = "area", support = 0.8)
zfigure(field, filtered, coarse, ncol = 3, share = TRUE)
```

A Gaussian width is a standard deviation. Mean and median filters use the specified radius. The window shrinks at the boundary. Measurements on opposite sides of a fault or narrow peninsula need different integer codes in `region`. Filtering preserves missing centres. A mask alone can leave valid cells on both sides of the gap in the same window.

For a gridded rate or temperature, use `method = "area"`. Use `"total"` for an amount already integrated over each source cell. For class codes use `"mode"` or `"fraction"` with a specified `code`. The coverage matrix records the fraction of each target cell with valid support. Target axes increase in source units. A spacing request retains complete intervals. Supply edges explicitly for a partial final interval. The result depends on the requested grid and remains unchanged on resize.

The rectangular calculations run on the selected slice in memory. For large delayed computations, the [rzarr example](code/regrid.R) filters and regrids before drawing. `zoverlap()` uses polygon intersections for meshes and projected grids. Choose a suitable equal-area CRS and inspect coverage near a map cut. Reuse weights only with matching source geometry, target geometry and source mask.

## Maps and sections

![California buoy measurements, gridded temperatures and simulated currents](img/coastal07.png)

The [California example](code/coastal07.R) uses daily buoy measurements and NOAA gridded observations from 23 July 2021. Five stations reported water temperature and six reported wind. Panel (e) illustrates projected arrows with simulated currents. Each panel uses the same Mercator extent and Natural Earth coastline.

The current and survey panels use cached Natural Earth data. To run the map below, first download the two layers with `zearth_data(10, layers = c("land", "coast"), cache = "CACHE", download = TRUE)`. Later draws use the same local files.

![Oblique survey cells and current vectors off southern Africa](img/swath.png)

`zmesh()` takes cell corners or vertex coordinates with a face matrix. A triangular field registered at nodes uses triangle means for the native fill. `zbands()` interpolates each band boundary on the triangular surface. On a projected map, `zrotate()` rotates the geometry and leaves text upright. Use `zcoast_labels()` for numbered coastal sections. `zpolygon_hatch()` preserves holes in supplied polygons.

```r
x <- seq(11, 24, length.out = 30)
y <- seq(-38, -28, length.out = 24)
east <- outer(y, x, function(y, x) -cos(x / 2) * sin(y))
north <- outer(y, x, function(y, x) sin(x / 2) * cos(y))
speed <- zplot(sqrt(east^2 + north^2), coords = list(lat = y, lon = x),
               label = "Simulated speed (m/s)", cmap = "tide")
zmap(speed, projection = "mercator", coast = FALSE) |>
    zvectors(east, north, reference = 1, length_mm = 5) |>
    zearth(scale = 10, layers = c("land", "coast"), cache = "CACHE") |>
    zframe(interval = 1, label_interval = 2)
```

Velocity components point towards the destination. For wind origins, supply bearings to `zbarbs()` or set `from = TRUE` in `zvectors()`. Use `angle` when the grid axes differ from east and north. Streamlines trace a single snapshot. The integration step is in coordinate units or degrees of latitude. Check convergence by halving the step and use shorter steps near narrow barriers. The default seeds form a regular lattice and can trace the same streamline more than once.

![Wind barbs, streamlines, wind rose and sounding](img/weather.png)

`zrose()` accepts time weights for irregular observations. The default denominator includes calms. `zpolar()` uses a full turn of 360 by default. Set `period = 24` for hour of day or `period = 180` for axial orientation. For vertical profiles use `zskewt()` with pressure in hPa, or `zts()` for temperature and salinity.

![Groundwater maps and a geological section with deviated boreholes](img/geology.png)

The [simulated groundwater survey](code/geology05.R) compares interpolation across a fault with interpolation restricted to each fault block. The same wells and search radius apply to both maps. Four inclined boreholes show the difference between measured depth along the hole and vertical depth below the collar. The gap in the second log marks missing core.

![Elevation and slope of Maunga Whau](img/terrain.png)

Use `zgis()` with a terra raster, stars object or GDAL raster path. Transfer the source grid to GeoTIFF with `zwrite_gis()`. GeoPackage export stores polygons or contour lines. Surfer ASCII and binary grids may need a separate CRS declaration. Use `zsave()` for a page with axes and a legend.

`zgrid()` accepts planar sample coordinates. Specify a variogram for ordinary kriging. The returned panel includes kriging variance. Separate fault blocks with matching sample and target region codes. A fault drawn with `zline()` affects the map alone. `zborehole()` computes a deviated survey path, and `zsection()` maps downhole intervals onto a section. For terrain analysis, use horizontal and vertical distances in metres. The simple viewshed samples the nearest grid cells along each ray. `zdrainage()` stops at flats and sinks.

![Field symbols, structural measurements and meteorological conventions](img/symbols.png)

The [symbol sheet](code/symbols.R) combines original zplot point and line designs with schematic bedding, foliation and thrust fault symbols informed by the [FGDC 2006 geologic map standard](https://pubs.usgs.gov/tm/2006/11A02/). Wind speed increments follow the [National Weather Service examples](https://www.weather.gov/hfo/windbarbinfo). The symbols use R graphics primitives under the package licence. The sheet illustrates scientific figures. Operational charts require the relevant authority’s symbols, datum and checks.

## Thermal events

![Daily temperature and heatwave intensity off Western Australia](img/thermal-events.png)

```r
data("sst_WA", package = "heatwaveR")
clim <- heatwaveR::ts2clm(sst_WA,
    climatologyPeriod = c("1982-01-01", "2011-12-31"))
events <- zevents(heatwaveR::detect_event(clim))
zfigure(zflame(events, as.Date(c("2010-11-01", "2011-05-01"))),
        zlolli(events, metric = "intensity_max"))
```

For heatwave3 supply one location’s event table and daily temperatures to `zevents()`. With daily event identifiers, intensities and categories use `zdaily()`. Dates describe the supplied record. An event crossing the selection boundary needs the complete event table for its original duration. Use `cold = TRUE` for cold spells. Threshold crossings are interpolated between successive valid days. Missing days interrupt both the line and the fill. Both workflows rely on the event membership supplied by the detection package.

Use `zevent_view()` with site, depth and event number to link a map, timeline and flame panel. The [Western Australian example](code/gallery07.R) checks the event against both packages. The right column illustrates a date window without observations.

![Peak date and daily temperature for a selected event off Western Australia](img/linked-scientific.png)

## Community data and statistical figures

![Spectrum, vector phase, correlations and a ternary plot](img/special.png)

`zspectrum()` takes a regularly sampled series. Set the time interval and unit to obtain frequencies in cycles per unit time. `zphase()` measures vector direction clockwise from north and omits calm observations. `zcorrelation()` reports the number of finite observations for each pair in `$pairs`. For a fitted linear model, try `zdiagnostics(lm(dist ~ speed, data = cars))`.

![Site scores, abundance scores and plant composition in dune meadows](img/dunes.png)

Use `zordination()` for site scores and `zabundance()` for a taxon-by-site matrix with sampling effort. A zero count at a surveyed site remains zero. A missing effort or zero effort leaves the site unsurveyed. `zternary()` takes fractions or percentages in left, right and top vertex order. Supply `normalise = TRUE` for counts. The panel records omitted rows. `ztree()` accepts a rooted tree with tip names and branch lengths.

`zdistribution()` returns the summaries behind histograms, bars, density curves, boxes and violins. Use `zribbon()` for supplied intervals or `zensemble()` for weighted empirical quantiles. `zbins()` records tile or hexagon counts. For dense observations `zdense()` can rasterise the points and keep overlaid labels editable.

Use `zmark()` to add observations and intervals, `zaxes()` for display limits, and `zedit()` to address a panel or layer. Choose named group colours with `zgroups()`. Combine matching keys with `zguide()` and link comparable ranges with `zlink()`. `zmosaic()` accepts nested figures, unequal widths and empty positions. `zinset()` places a locator in a panel. For small fields use `zeditable()` before saving an SVG with `description` for accessible text.

Run `Rscript code/gallery05.R CACHE`, `Rscript code/geology05.R` and `Rscript code/symbols.R` to reproduce the seven figures. The gallery uses heatwaveR, heatwave3 and vegan alongside zplot's optional spatial and graphics packages. Populate the cache once with `zearth_data(10, layers = c("land", "rivers", "coast"), cache = "CACHE", download = TRUE)`.

