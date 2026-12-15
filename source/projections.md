## Choose where to label the map

On the Lambert map, the longitudes follow the southern arc and the latitudes appear along the western edge. On the polar map, the longitudes follow the rim. The latitude labels run from 80°S to 40°S along 160°W.

Run the [R script](../code/projections.R) once. To try automatic labels on the same January field, run the following lines in the same R session.

```r
zmap(january, projection = "lambert", extent = c(-6, 54, -57, -15)) |>
  zcartography(labels = "degrees", interval = c(20, 10), sides = c("top", "right"))
```

Change `"degrees"` to `"dms"` for degrees, minutes and seconds. The first interval sets the spacing of the meridians and the second sets the spacing of the parallels. On a full polar map, longitude labels follow the rim regardless of the choice of sides.

## Turn the labels or change the notation

Set `signed_example <- TRUE` near the top of the script and run the script again. Open `projections-signed.png` alongside the original. The latitude 30°S now appears as −30°. The regional longitude labels tilt by 25° and the polar longitude labels sit horizontally inside the circle.

To try a single change, set `signed_example <- FALSE` and edit one of the settings below. These variables belong to the example. The script draws the grid with `zcartography(labels = "none")` and uses `zmark()` for the ticks and text.

| What you want to change | What to edit in the script |
|---|---|
| Notation and size | Choose `"compass"` or `"signed"` for `label_format`. Set `label_size` in points. |
| Grid and tick spacing | Set `region_step` or `polar_step` to a pair of intervals in degrees, longitude first. |
| Tick marks | Set `tick_length` in degrees along the grid line and `tick_width` in mm. A width of zero hides the marks. |
| Regional label positions | Set `lon_y` to a latitude. The pairs `lon_offset` and `lat_offset` shift the text in mm, first horizontally and then vertically. Positive values move the text right and up. |
| Regional label angles | Set `lon_angle` and `lat_angle` in degrees anticlockwise from horizontal. |
| Polar longitudes | Choose `"tangent"`, `"radial"` or `"horizontal"` for `rim_style`. Adjust `rim_gap` in mm. |
| Polar latitudes | Set `ring_lon` to the meridian for the labels. Negative longitudes are west of Greenwich. |

Check the labels at the final page size. A larger font or a closer grid may require more space between labels, and moving the text across a temperature contour can reduce contrast.
