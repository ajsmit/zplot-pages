## What does a colour mean?

Look at the purple area on the west coast. We use one colour for all the polygons attributed to Hualālai in the [USGS geological database](https://doi.org/10.5066/P9YWXT41). Fine lines within that area mark contacts between map units. The same volcano produced rocks of different ages. To investigate the age of a particular unit, consult the unit descriptions in [Sherrod and colleagues' geological map of Hawaiʻi](https://doi.org/10.3133/sim3143).

We combine the polygons by the value of the `Volcano` field. The preparation script repairs invalid geometry before joining the polygons and retains the contact lines in a separate layer. The label for each area identifies a group of units. Use surveyed summit coordinates if you want to mark individual peaks.

## Which faults should we draw?

The database records whether a fault is concealed (`IsCon`) separately from confidence in its existence (`ExiConf`). We select normal faults with certain existence, then use dashed strokes for concealed sections. The strokes show the mapped traces. A symbol on the downthrown side would require a verified direction for each trace.

Follow a trace near Kīlauea and compare the solid and broken segments with the samples in the key. Change the concealed line to `linetype = "dotted"` and export again. The sample changes with the line because `zsheet(key = "auto")` uses the labelled layers on the map.

<figure><a href="../img/hawaii-geology-detail.png"><img src="../img/hawaii-geology-detail.png" alt="Contacts and normal faults around Kīlauea. Dashed lines indicate concealed sections of normal faults."></a><figcaption>Contacts and normal faults around Kīlauea. Dashed lines indicate concealed sections of normal faults.</figcaption></figure>

## Place a name inside a region

On a projected grid, zplot selects the largest part of each polygon. With current spatial libraries, the first candidate position is the centre of the largest circle that fits inside that part. The algorithm accounts for holes. A long name can still cross a narrow boundary, so inspect the final PDF at print size.

Try removing the `offset` argument. The correction for Kīlauea shifts the name 5 mm west and 2 mm south on paper. We use the name as a unique identifier in this grouped table, so changing row order preserves the correction.

At 1:600,000 each millimetre on paper represents 600 m on the grid. The script uses that conversion and the south-west corner of the map to locate the centre of each printed name. We check each centre against the matching region with `st_within()`. A centre can fall inside a polygon while the first or last letters extend beyond the boundary, so the width of the name still needs a visual check.

## Reproduce the sheet

Install zplot, sf and digest. The plotting script downloads a verified copy of the prepared data. For a local reconstruction, install terra as well and run the preparation script in an empty directory. Run `Sys.setenv(ZPLOT_HAWAII = getwd())` before plotting. Print at actual size on A3 paper. Compare the [submarine flanks](hawaii-depth.html) at the smaller scale of 1 to 1,000,000.

Explore both datasets along [a surface profile across Hawaiʻi](hawaii-profile.html).
