## Where does the continent end?

Follow the pale band from the Gulf of Guinea to the southern tip of Africa. The water off the Cape deepens over a different distance from the water off Namibia. To compare shelf widths, measure across the shelf on the source grid. The oblique view shortens distances towards the northern edge.

The signed heights come from the [NOAA ETOPO 2022 surface model](https://doi.org/10.25921/fd45-gt74). The preparation script resamples the one arc minute grid to 3 km cells in the Equal Earth projection centred on 17° E using bilinear interpolation. The heights remain relative to the EGM2008 geoid. Low land below the geoid can share a colour with shallow water. The colour change at zero gives an elevation reference, and a separate shoreline is needed to identify land.

## How does the light change the view?

Keep the camera fixed and set `rays = 0` to remove shadows on the terrain. The [Horn of Africa](rift.html) shows how to cast shadows from two lights and reduce skylight in valleys. Compare the Ethiopian Highlands and the continental slope west of southern Africa. The terrain retains the same height in both views. The warm north-western light and the cooler fill light affect the colour of inclined surfaces. The front of the raised key shows each colour under neutral light.

Try `altitude = 90`, `perspective = 0` and `exaggeration = 1` for a plan view. Retain `shading = 19` to compare the same illumination. For measured heights, sample the elevation array directly.

The script uses portable C++. On Macs with an OpenCL graphics device, `engine = "gpu"` in `zlandscape()` runs the shadow calculation on the graphics processor. Both methods use the same ray search. The first run includes compilation time.

The colour bar casts a shadow from a ramp. Its height above the lowest colour anchor uses the central vertical scale of the model before foreshortening. If you change the drawing width, set `map_width_mm` to the new image width. For a matte surface leave `gloss = 0`. To inspect highlights on the ridges try `gloss = 0.4` and `shininess = 48`. Compare both views before using a glossy surface to distinguish colour classes.

## Why does the shadow extend further off some coasts?

On the [second sheet](../print/africa-land.pdf) the Natural Earth country polygons define the African land area. The light comes from the west-north-west at 24° above the horizon. Trace the shadow along the east coast. Higher ground can project a shadow across lower ground and beyond the coast. Lowering the light lengthens the shadow. Set `shadow = 0.003` for a sharper edge. The shape depends on the terrain heights and vertical exaggeration.

If your GIS needs the projection separately, save the [land and sea coordinates](../data/africa-relief.tif.aux.xml) and the [land coordinates](../data/africa-land.tif.aux.xml) beside the corresponding TIFFs. The R script checks each download and restores the projection when the companion file is absent.
