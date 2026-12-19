## Follow a transect from ocean floor to island

Start at A and follow the line towards B. The first change in the colour of the profile marks the coast. Farther east, the line passes through terrain attributed to Hualālai, Mauna Loa and Kīlauea. Compare the gradient on either side of the highest point. Where is the steepest descent relative to the coast?

We combine signed elevations from [NOAA ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) with polygons and fault traces from the [USGS geological database](https://doi.org/10.5066/P9YWXT41) accompanying [Sherrod and colleagues' map](https://doi.org/10.3133/sim3143). On the [depth sheet](hawaii-depth.html) we masked the land. Here we retain both sides of the shoreline and use the EGM2008 geoid as the common vertical reference. The dashed horizontal line marks zero elevation.

## Use the same route for both panels

The map uses Universal Transverse Mercator (UTM) zone 5N. Supply eastings and northings in metres, in the order you want to travel. The route begins at the first pair of coordinates. Each additional pair extends the route from the previous vertex. A bend increases the distance relative to the straight line between the endpoints.

```r
section <- zprofile(map,
  x = c(145000, 340000), y = c(2200000, 2110000),
  spacing = 500, datum = "EGM2008", exaggeration = 5,
  layers = c("volcanoes", "Normal fault", "Concealed fault")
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

## Which part of the route should we enlarge?

Look for the short Mauna Loa interval near 69 km on the A3 sheet. Can you distinguish both boundaries? Measure the space available on the exported page before changing the grid spacing or the line widths.

```r
proof <- zsave(art, "check.pdf", 297, 420, layout_report = "check")
subset(proof$profiles, crowded)
```

The check uses the dimensions of the profile inside the sheet. The horizontal length of the Mauna Loa interval is about 0.11 mm. For two successive fault marks, zplot measures the horizontal gap between their outer edges. The measurement includes the open circles on concealed faults. A negative gap indicates horizontal overlap.

The default clearance of 0.5 mm is a printing preference. Adjust `clearance_mm` in [zprofile()](../reference/zprofile.html) to suit the paper and the intended viewing distance. With the default setting, the A3 check flags five short intervals and four gaps between fault marks. Only complete visible intervals contribute to the check. An isolated polygon contact has zero length and appears in `section$intersections` with `kind = "contact"`.

## Compare the proposed enlargements

Let's prepare a separate figure 210 mm wide and 180 mm high. The upper panel shows the full route and the lower panel shows the selected range. Use the same page dimensions for the trial and the final export.

```r
trial <- zenlarge(section, 210, 180)
trial$candidates
subset(trial$index, crowded)
zenlarge(section, 210, 180, x = c(119, 130))$candidates
```

The starting distances refer to A throughout. [zenlarge()](../reference/zenlarge.html) groups neighbouring warnings and tests up to five ranges. Each trial measures the two panels at the requested size. The recovered count includes only features that now have enough horizontal space. The unresolved count includes warnings outside the selected range.

Choose the area you wish to discuss. For the fault traces on the eastern side of the island, I used 119 to 130 km. Compare the solid and dashed marks near 125 km.

```r
pair <- zenlarge(section, x = c(119, 130), approve = TRUE)
report <- zsave(pair, "east.pdf", 210, 180, layout_report = TRUE)
subset(report$profiles, panel == 2)
```

<figure><a href="../print/hawaii-profile-east.pdf"><img src="../img/hawaii-profile-east.png" alt="Profile across Hawaiʻi with the 119 to 130 km section enlarged below the overview."></a><figcaption>Eastern detail. The blue and orange intervals show terrain attributed to Kīlauea and Mauna Loa. Dashed marks indicate concealed faults. <a href="../print/hawaii-profile-east.pdf">Download the eastern PDF</a>.</figcaption></figure>

The short blue interval near 122.5 km occupies about 1.45 mm in the detail. Near 125 km the two concealed fault strokes are 5.84 mm apart. The open circles extend beyond the strokes, leaving a gap of 4.80 mm in the layout report. Check the distances in the intersections table if two traces coincide. Enlarging the figure cannot separate marks at the same distance.

What happened to the warning near 69 km? The eastern detail excludes that part of the route. Choose a second range on the western side.

```r
west <- zenlarge(section, x = c(65, 73), approve = TRUE)
zsave(west, "west.pdf", 210, 180)
```

<figure><a href="../print/hawaii-profile-west.pdf"><img src="../img/hawaii-profile-west.png" alt="Western detail with the short Mauna Loa interval between two Hualālai intervals."></a><figcaption>Western detail from 65 to 73 km. The short orange interval near 69 km measures about 2.14 mm on the exported page. <a href="../print/hawaii-profile-west.pdf">Download the western PDF</a>.</figcaption></figure>

Both details retain fivefold vertical exaggeration and the EGM2008 datum. Try comparing `pair$panels[[2]]$transect` with `section$transect`. The enlargement uses the original samples. The extra detail in the coloured line comes from the polygon boundaries.

## What if you have only bathymetry?

Use the depth grid from the same archive. In that file, depth increases downwards and the land cells are missing. Keep the route unchanged.

```r
sea <- zplot(file.path(folder, "depth.tif"), aspect = "equal")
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
  layers = c("volcanoes", "Normal fault", "Concealed fault")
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
