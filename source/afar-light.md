A ridge can obscure a volcano in an oblique view. The camera projects each named site onto the triangular terrain surface and compares its depth with the nearest visible terrain. Try reducing the camera altitude, then inspect `view$data$sites` to see which sites disappear. The volcano coordinates come from the Smithsonian Global Volcanism Program entries for [Erta Ale](https://volcano.si.edu/volcano.cfm?vn=221080) and [Dabbahu](https://volcano.si.edu/volcano.cfm?vn=221113).

Two coloured lights cast shadows over [NOAA ETOPO 2022](https://doi.org/10.25921/fd45-gt74). The colours follow elevation, so low land in the Danakil Depression can share a colour with the seabed. Select `receiver = "slope"` to weight reflected light by the angle at which light strikes a slope. Set `bounce = 0` to remove the reflected component. The calculation uses one reflection from terrain above the local horizontal plane and omits light from below.

The locator shows the extent before rotation. Compare the four scores in `view$data$inset$cost`. Lower scores favour empty space and avoid named sites. You can choose a different corner explicitly if the suggested position covers an area of interest.

### Compare receivers under the same light

Run the full script, then compare the two views below. The terrain, lamps and camera remain fixed while the orientation of the receiving surface changes.

```r
reflect <- function(mode) {
  zlandscape(z, lights = lamps, shading = 16, exaggeration = 23,
             altitude = 43, bearing = 348, rays = 32,
             bounce = 0.68, receiver = mode)
}
print(reflect("horizontal"))
print(reflect("slope"))
```
