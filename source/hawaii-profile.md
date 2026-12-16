## Follow a transect from ocean floor to island

Start at A and follow the line towards B. The first change in the colour of the profile marks the coast. Farther east, the line passes through terrain attributed to Hualālai, Mauna Loa and Kīlauea. Compare the gradient on either side of the highest point. Where is the steepest descent relative to the coast?

We combine signed elevations from [NOAA ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) with polygons and fault traces from the [USGS geological database](https://doi.org/10.5066/P9YWXT41) accompanying [Sherrod and colleagues' map](https://doi.org/10.3133/sim3143). On the [depth sheet](hawaii-depth.html) we masked the land. Here we retain both sides of the shoreline and use the EGM2008 geoid as the common vertical reference. The dashed horizontal line marks zero elevation.

## Use the same route for both panels

The map uses Universal Transverse Mercator (UTM) zone 5N. Supply eastings and northings in metres, in the order you want to travel. The route begins at the first pair of coordinates. Each additional pair extends the route from the previous vertex. A bend increases the distance relative to the straight line between the endpoints.

```r
section <- zprofile(map,
  x = c(145000, 340000), y = c(2200000, 2110000),
  spacing = 500, datum = "EGM2008", exaggeration = 5,
  layers = c(names(cols), "Normal fault", "Concealed fault")
)
head(section$transect)
section$intersections
```

Use the complete script below to prepare `map` and `cols`. We sample each leg by bilinear interpolation at intervals of at most 500 m. The horizontal axis gives cumulative distance in kilometres. Fivefold vertical exaggeration makes a 1 km change in elevation five times as long on paper as 1 km along the route. Try setting `exaggeration = 1` and compare the apparent slopes.

<figure><a href="../img/hawaii-profile-detail.png"><img src="../img/hawaii-profile-detail.png" alt="Signed elevation along the transect, with surface units and intersections with mapped faults."></a><figcaption>Elevation from A to B relative to the EGM2008 geoid. The short strokes indicate intersections with mapped normal faults.</figcaption></figure>

## How narrow a unit can we distinguish?

Look near 69 km in `section$intersections`. A short interval attributed to Mauna Loa lies between two intervals attributed to Hualālai. We calculate its length directly from the intersected polygons.

```r
units <- subset(section$intersections, to > from)
transform(units, length_m = round(to - from))
```

The interval is about 91 m long. In the profile, several narrow intervals can occupy less than a millimetre on paper. The table helps us identify boundaries that are difficult to distinguish at A3. A finer sampling interval cannot recover terrain detail absent from the elevation grid. The precision of a computed intersection also depends on the accuracy of the mapped boundary.

A row with equal start and end distances marks a point intersection. Concealment describes the mapped fault trace. The fault depth and dip remain unknown along this route, so the profile shows only the intersections at the surface. Use borehole surveys and measured lithological intervals with [zsection()](../reference/zsection.html) to examine subsurface observations.

## What if you have only bathymetry?

Use the depth grid from the same archive. In that file, depth increases downwards and the land cells are missing. Keep the route unchanged.

```r
sea <- zgis(file.path(folder, "depth.tif"), aspect = "equal")
offshore <- zprofile(sea,
  x = c(145000, 340000), y = c(2200000, 2110000),
  positive = "down", datum = "EGM2008", exaggeration = 5
)
table(is.finite(offshore$transect$value))
zsave(offshore, "offshore.png", 220, 76, dpi = 135)
```

Compare the resulting gap with the section across the island. The offshore samples still have positive depths in the table. On the plot we show the seabed below zero elevation. Replacing a missing depth with zero would draw an artificial flat surface across the island.

## Try a different route

Insert an intermediate vertex at an easting of 241,250 m and a northing of 2,193,750 m. Use the same starting and ending positions. Rebuild the sheet with the revised profile and compare the maximum sampled elevations and lengths of the two routes.

```r
bent <- zprofile(map,
  x = c(145000, 241250, 340000),
  y = c(2200000, 2193750, 2110000),
  spacing = 500, datum = "EGM2008", exaggeration = 5,
  layers = c(names(cols), "Normal fault", "Concealed fault")
)
compare <- function(p) {
  c(length_km = max(p$transect$distance) / 1000,
    highest_m = max(p$transect$value, na.rm = TRUE))
}
rbind(straight = compare(section), bent = compare(bent))
sheet <- zsheet(map, "A bent transect", profile = bent, key = "auto")
zsave(sheet, "bent.pdf", 297, 420)
```

## Reproduce the A3 sheet

Install zplot, sf, terra and digest. Run the complete script in a writable folder. It downloads the prepared layers and checks both files. To repeat the spatial processing, run both preparation scripts in an empty directory and set `Sys.setenv(ZPLOT_HAWAII = getwd())` before running the plotting script. Print at actual size for the stated map scale of 1:800,000.
