Turn the camera to face east and set `perspective = 0`. Projected northing then gives the horizontal position in both views. The upper view combines distance from the camera with depth, so two points at the same depth can appear at different heights. Compare the lower section to see the reported depth of each event. Lake names mark approximate latitudes.

The [USGS earthquake records](https://earthquake.usgs.gov/fdsnws/event/1/) include 401 events in this window. Of the 401 depths, 335 are exactly 10 km. [A depth of 10 km can be assigned by default](https://www.usgs.gov/faqs/why-do-so-many-earthquakes-occur-a-depth-10km). The file retains event identifiers and reported depth errors where available. The symbols show point estimates and can overlap.

The [depth reference varies](https://www.usgs.gov/faqs/what-reference-datum-used-earthquake-depths) between earthquake solutions. For display we place each hypocentre below a common nominal zero, with [ETOPO 2022](https://doi.org/10.25921/fd45-gt74) terrain at 53% opacity. Use the original event solutions for comparisons with geological interfaces.

### Compare the same events at two viewing angles

Run the full script below to prepare the elevation grid `z` and the locations `q`. Keep the elevation multiplier and opacity constant while changing the camera angle. Only the apparent separation of events changes.

```r
look <- function(angle) {
  zlandscape(z, sites = q, bearing = 90, altitude = angle,
             perspective = 0, exaggeration = 9, opacity = 0.53)
}
print(look(12))
print(look(55))
```
