## From the Andes to the ocean floor

Follow the profile east from the Pacific Ocean. The narrow trough just west of the Andes marks the Peru–Chile Trench. In the South Atlantic, the seabed rises towards the Mid-Atlantic Ridge near 13°W. The profile follows 23.25°S, the latitude of the deepest cell in this grid. Each value is a mean over half a degree of latitude and longitude, so a narrow trench can be deeper than the profile suggests.

The panorama looks north with the water removed. The perspective shortens distances in the north, and the exaggerated vertical scale makes the continental slopes look steep. Use the profile to compare elevations in metres. Print the poster at actual size on landscape A3 paper.

## Recreate the view

The script downloads [Ulrich Weber’s half-degree grid](https://github.com/MakieOrg/Makie.jl/blob/8bb5a760ca97f41efbf11278af8c93df6ab0bc68/RPRMakie/examples/ETOPO1_halfdegree.nc) and checks the file before opening the NetCDF array. The cell means come from the bedrock version of [NOAA ETOPO1](https://www.ncei.noaa.gov/products/etopo-global-relief-model) (Amante and Eakins, 2009). In Greenland and Antarctica, the relief follows the bed beneath the ice.

The [RPRMakie topography example](https://docs.makie.org/stable/explanations/backends/rprmakie#Advanced-custom-material-earth_topography.jl) inspired the lighting and the coral colour of the highlands. Here, `zobjects()` joins neighbouring cell centres with triangles. The colour of each slope depends on its elevation and the light reaching the surface. The script approximates the reflections in the original rendering and uses `zcamera()` to draw three adjoining parts of the same view at print resolution.

Try changing `threshold` from 0.70 to 0.80. The colour change then occurs 80% of the way from the lowest cell mean to the highest. Compare the Andes and the Tibetan Plateau in the two panoramas. The terrain stays fixed while the area highlighted in coral changes.
