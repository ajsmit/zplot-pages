## What darkens a valley?

Follow the pale ridge on the right of the enlargement. Compare the opposite slopes in A and B first. Both views use the same warm north-western light, blue eastern light and weaker light from the south. In A each slope receives light according to its orientation. In B a higher ridge can block either of the first two lights. Where both lights are obstructed, diffuse skylight still illuminates the valley.

In C the surrounding terrain also obscures part of the sky. The highest visible slope in each of eight directions determines how much diffuse light reaches a horizontal surface. With `occlusion = 0.82`, 82% of the diffuse light varies with that estimate. The rest remains uniform. The main map uses the settings in C.

## Try changing one light

In the script, set `lamps$trace[2] <- FALSE` just before the call to `relief()`. The blue light still illuminates east-facing slopes, including slopes behind a ridge. Restore the original setting and change `lamps$radius[2] <- 0` to give the eastern light a sharp shadow. A larger radius makes the transition from shade to direct light more gradual.

For a light with a positive angular radius, zplot samples seven vertical strips across the disc. Each search estimates the visible fraction of one strip. On this 3 km grid, `rays = 48` limits the search to 144 km in the projected plane. The detail includes an extra margin for ridges outside the frame. The optional macOS GPU and the default C++ calculation use the same search.

## Which positions and heights can I measure?

The [NOAA ETOPO 2022 grid](https://doi.org/10.25921/fd45-gt74) gives heights relative to the EGM2008 geoid. Use the grid for elevation measurements. Lighting changes the displayed colours and the slopes used for shading are exaggerated fourteenfold. These studio lights illustrate relief. Estimating solar exposure requires actual sun positions and slopes.

The [Natural Earth](https://www.naturalearthdata.com/) coastline and lakes are separate vector features at 1:50 million. The first run downloads both layers into the zplot cache. The script uses terra, sf and digest. The overhead view preserves the projected positions of the outer cell centres. An oblique view would require projecting each feature onto the visible terrain.

Compare the [continental relief and bathymetry](africa.html) from the same elevation grid.
