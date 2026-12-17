## How deep does the ring extend?

On 6 June 1999 the centre lay at 17.55°E, 38.08°S. By 5 August the centre lay 337 km to the north-west, at 14.12°E, 36.77°S. The distance is the WGS84 geodesic between the two positions. The static sheet shows 8 July.

Follow the 12 °C line beneath the white dot in A. Compare its depth with the salinity contours in B. The sections move with the centre of the ring, so changes along the line can reflect both geographic position and time. The 12 °C surface and the salinity threshold describe water properties. An estimate of the depth of trapped water would require a separate test of circulation.

The [SSALTO/DUACS eddy atlas](https://doi.org/10.24400/527896/a01-2026.001) supplies the position of anticyclonic track 276154, segment 27. The gold contour shows a +0.30 m sea-level anomaly in [DUACS](https://doi.org/10.48670/moi-00148). White curves follow the surface geostrophic velocity for each date. The pink line connects the selected centres up to that date.

Use `zslab()` to load one temperature and one salinity volume per frame. The [GLORYS12V1 reanalysis](https://doi.org/10.48670/moi-00021) assimilates satellite altimetry and hydrography. The agreement between the three-dimensional field and the altimetric track therefore depends in part on shared observations.

The animation uses 16 positions at four-day intervals. The archive retains five later dates for inspection. The source temperature at about 763 m depth south of the ring fell below 0 °C on all five dates and reached −2.84 °C on 17 August. The cause remains unresolved. The illustrated sequence ends before the anomalous values.

For a local animation, run `Sys.setenv(ZPLOT_RING_MOVIE = "yes")` before the script. Set `engine = "gpu"` in the frame call to test the optional macOS OpenCL renderer. The publication version uses the CPU.
