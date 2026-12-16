## How does the sequence of rocks change across the valley?

Follow a line from west to east across the map. Sandstone, the oldest unit in this simulation, occurs along the anticline. Gravel, the youngest unit, occurs along the syncline. Arrows point away from the anticlinal axis and towards the synclinal axis. We drew the inferred syncline with a short dash.

The geology, river and survey sites are simulated. The exercise uses **sf** and zplot. All positions are in metres on a projected grid. The [USGS geological symbol guide](https://ngmdb.usgs.gov/fgdc_gds/geolsymstd/fgdc-geolsym-apppreface.pdf) illustrates the distinction between the type of structure and the confidence in its mapped location. Check the requirements of your geological survey before preparing a formal sheet.

## Simplify the geological contacts once

Two adjacent rock units share the same contact. If you simplify each outline separately, the resulting edges can diverge. Supply all units together to [zgeneralise()](../reference/zgeneralise.html) before assigning the colours.

```r
units <- zgeneralise(beds, scale = 25000, tolerance_mm = .24)
```

At 1:25,000 the paper tolerance corresponds to 6 m on the ground. The script checks the combined area against the rectangular survey extent. The calculation also checks that the rock names retain their original order. For an isolated unit whose exact outline you need to retain, specify its row number in protect.

## Separate confidence from fold type

Use [zline()](../reference/zline.html) to draw the axes. Change the location argument on the syncline from inferred to accurate and redraw the sheet. The trace becomes solid and the arrows still point inwards. Update the legend wording whenever you change the confidence level. For contacts and faults, the same argument distinguishes accurate, approximate, inferred and concealed traces.

## Retain a reference station at smaller scales

We assigned a maximum scale denominator to each station. Station B would usually appear only at 1:10,000 or larger. We retained B because the survey team uses B as a reference. Stations D and E fall outside their selected scales. Inspect the decision for every station.

```r
attr(selected, "selection")
```

Try a scale denominator of 10,000 in the call to [zfeatures()](../reference/zfeatures.html) and compare the station list. To draw the entire valley at that scale you will need a larger sheet.

## Repeat the name of a river

The same river extends beyond both edges of the map. We set a repeat distance of 76 mm. Zplot measures each continuous reach in the drawing and tries to place a name within each interval. It checks the curvature and nearby lettering before drawing the name. A gap in the coordinates starts a new reach.

```r
subset(proof$labels, type == "path")
```

Omit the repeat distance to request one name across the whole feature. This is useful on a small locator map.
