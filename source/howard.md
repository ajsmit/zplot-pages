## Where does the terrain intersect each borehole?

Follow the line from A towards B. The collar of C-501 lies near the southern end of the route. C-114 lies farther north, on higher ground. Each red stroke in the section shows the apparent dip of a fracture in the vertical plane through the two collars. The section uses equal horizontal and vertical scales.

The [US Geological Survey (USGS) report, Table 1](https://pubs.usgs.gov/sir/2009/5120/pdf/report-app_combined/sir2009-5120_text-cvrs-app_508.pdf#page=16) gives the coordinates and elevations of the two collars. We retained all entries classified as “Fracture” in the acoustic televiewer logs in [Tables 5F–1 and 5G–1](https://pubs.usgs.gov/sir/2009/5120/pdf/Appendixes%201-6_individual/sir2009-5120_apx05.pdf#page=35). There are 15 for C-114 and four for C-501. The tables distinguish minor and partial fractures from this category. The drawing represents a selection of the logged structures.

## Establish the grid and the two north references

Run the R script below with **sf**, **terra** and **digest** installed. The script downloads a checked, 240 by 220 cell window of [USGS 3D Elevation Program terrain](https://www.sciencebase.gov/catalog/item/6402def7d34e69298812c372). The source is the Maine MidCoast 2021 survey. Each cell spans 1 m. You can also [prepare the window from the original tile](../data/howard-build.R). That operation selects the original cells without resampling. Compression and file metadata can differ between versions of the geospatial libraries, so the checksum in the example applies to the supplied file.

The published borehole coordinates use the North American Datum of 1983 (NAD83). Project the positions into Universal Transverse Mercator zone 19N, the coordinate system of the terrain grid. The fracture directions refer to true north. To express a bearing relative to grid north, project a second point slightly north of each collar and compute the direction of that short segment on the grid. Add the resulting signed angle to both the borehole azimuth and the fracture dip direction.

## Use one route

We extend the line through both collars by 35 m at the southern end and 42 m at the northern end. Check the coordinates before sampling. The terrain and survey elevations refer to the North American Vertical Datum of 1988 (NAVD 88).

```r
terrain <- zprofile(map, route[, 1], route[, 2], spacing = 1, datum = "NAVD 88")
head(terrain$transect)
```

Pass this profile to [zborehole()](../reference/zborehole.html) as the section. Both surveys then use the same direction and distance origin. The section shows the measured elevation of each collar separately from the interpolated terrain. The logs date from 2006, and the terrain survey is more recent.

## Account for the casing height

The table of borehole locations gives the elevation of the top of each casing and a correction to ground level. We subtract the correction and convert feet to metres. For C-501, Table 1 gives a correction of 2.70 feet, while the acoustic log gives a casing height of 3.3 feet. We use Table 1 for ground elevation and the appendix for distances measured from the casing during logging. The difference of 0.60 feet (about 0.18 m) introduces uncertainty in the absolute position of the casing.

The appendix gives true vertical depth below ground for every fracture. We use those depths to calculate fracture elevations directly. The script checks all 19 elevations. Horizontal positions depend on the straight segments we assume between observations and the published borehole bearings. The paths stop at the last selected observations.

## Inspect the closely spaced fractures

<figure><a href="../print/howard-logs.pdf"><img src="../img/howard-logs.png" alt="Enlarged sections through the two boreholes at equal horizontal and vertical scales."></a><figcaption>Sections at C-501 and C-114. Distance is measured from A. Red marks show apparent dips with a common drawing length of 1.6 m.</figcaption></figure>

```r
section <- zsection(holes, structures = obs, surface = terrain, trace_m = 4)
section$structures[, c("hole", "depth", "chainage", "offset", "apparent_dip")]
```

The offset is the horizontal distance from a measurement to the section line. The script checks that every observation lies within 12 m of the route. Try reducing the corridor to 5 m and inspect the `inside` column before drawing. Closely spaced measurements can still overlap in the enlarged views. Consult the [projected observations](../code/howard.csv) for the separate angles. A short stroke describes local orientation only. Inferring continuity between the holes would require further evidence.
