## Where do the contacts change position?

Trace the pale blue limestone across the two faults. The contacts change position at each fault. We constructed the polygons on either side independently to illustrate displaced units. All measurements, offsets and names in this drawing are simulated.

The script below uses **sf** to intersect each rock unit with three fault blocks. The same vertices define the top of one unit and the base of the next. This avoids narrow overlaps or gaps where two colours touch.

## Give the rock unit a colour and a pattern

Use `formation` on a polygon layer. The outline colour supplies the ink for the pattern, and the fill determines the background. The pattern is drawn in physical units. A polygon hole remains blank, and each legend sample uses the same strokes as the corresponding rock unit.

```r
zlayer(map, unit, formation = "granite", label = "Granite",
       fill = "#ECA798", colour = "#864D45", width_mm = .2)
```

The example includes sandstone, shale, limestone, conglomerate and granite. These are illustrative symbols. For a map series with prescribed geological conventions, compare the required symbols with the [USGS geological symbol reference](https://ngmdb.usgs.gov/fgdc_gds/geolsymstd/downloadbytheme.php).

## Which side of the fault receives the symbol?

The ball and bar mark the downthrown side of the normal fault. The triangles mark the hanging wall of the thrust. We supply one dip direction for each trace, in degrees clockwise from grid north. The local tangent and the bearing determine the side at each mark.

```r
zline(map, left[1:5, 1], left[1:5, 2], "fault",
      fault = "ball-bar", dip_direction = 65, key = "Normal fault")
```

Reverse both coordinate vectors and compare the marked side. Split the line into separate traces where dip direction changes. With unknown direction use `fault = "plain"`. The source of a mapped fault trace alone cannot establish which block moved down.

## Letter the visible part of a path

The river, ridge and 150 m isobath use the same curved lettering procedure. Supply coordinates in traversal order or pass an **sf** line directly to [zline()](../reference/zline.html). The text follows the local tangent. Zplot tests both sides of the line and rejects positions where the letters would cross another mapped boundary or extend beyond the frame.

```r
subset(report$labels, type == "path")
```

A multipart river receives one name per call. Disconnected reaches remain separate when the text is fitted. To see the effect of less space, increase the label size or draw the map at a smaller scale. Inspect the omitted labels and their reasons before choosing a different route or a larger sheet.
