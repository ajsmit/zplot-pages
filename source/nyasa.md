Where did the survey vessels collect seismic profiles? The plan view on the left shows 500 m cells with positive depth picks. The continuous surface in the centre includes interpolated areas. The oblique view shows the [Malawi Active Fault Database](https://doi.org/10.1029/2022GC010425) traces projected onto the lake floor beneath a translucent plane. A mapped fault trace gives no indication of the fault plane at depth.

Check the sign before converting the [gridded bathymetry](https://doi.org/10.26022/IEDA/330928) to depth. We compared the grid with [lake floor horizon picks](https://doi.org/10.26022/IEDA/330929) from Scholz and Lyons (2022), Marine Geoscience Data System (MGDS). For the 589,202 positive-depth picks with a grid value, the median difference between the grid and the reported floor elevation was zero metres. Elevation plus depth gives 474 m. We therefore subtract floor elevation from 474 m to obtain depth. The key shows the colours before illumination and water tint.

The Lake Malawi sheet adapts the two MGDS datasets under [CC BY-NC-SA 3.0 US](https://creativecommons.org/licenses/by-nc-sa/3.0/us/). See [Lyons et al. (2011)](https://doi.org/10.1016/j.palaeo.2009.04.014) for seismic interpretation. [Fault geometry](https://doi.org/10.5281/zenodo.5507190) from Williams et al. (2022) retains [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The archive includes the original credits. The sheet is unsuitable for navigation.

### Separate the water colour from the depth scale

After running the full script, keep the camera fixed and change only the opacity of the water. The last two hexadecimal digits give the alpha channel. The floor stays at the same elevation in both views.

```r
lake <- function(tint) {
  zlandscape(z, values = 474 - z, breaks = bands, colours = sea,
             exaggeration = 62, shading = 31, altitude = 34, bearing = 23,
             water = list(level = 474, colour = tint))
}
print(lake("#37BCDF00"))
print(lake("#37BCDF47"))
```
