How well does a one-degree model represent changes across the western Afar margin? The colours on the sides show interfaces from [CRUST1.0](https://igppweb.ucsd.edu/~gabi/crust1.html) by Laske, Masters, Ma and Pasyanos (2013). We retain the original cell values when reprojecting the nine surfaces. The top shows model elevation. The stepped changes on the walls follow the model grid. Each face shows a section along the outer edge of the selected volume.

Compare the squares below the block with the station estimates from [Ahmed et al. (2022), Table 1](https://doi.org/10.1016/j.jafrearsci.2022.104570). The authors estimated crustal thickness from seismic receiver functions. We subtract station elevation from thickness to express the depth of the Mohorovičić discontinuity (Moho) relative to sea level. Bars show the reported errors in thickness. The shaded sections interpolate between stations in longitude only. Neither section constrains the boundary beyond the sampled stations.

The printed longitude and latitude headings appear reversed. The station locations in Ethiopia correspond to longitudes near 39 to 41°E and latitudes near 12 to 14°N. The downloadable table uses that geographical assignment. Check station coordinates before applying the comparison elsewhere.

### Cut the block along a different edge

Run the full script below once. The array `r` contains heights in metres. Crop all nine bands together so that the surface and every contact retain the same grid. The first three sediment layers share one colour. Equal heights allow a unit to thin to zero.

```r
cut <- terra::crop(r, terra::ext(1950000, 2400000, 1494000, 1800000))
section <- zlandscape(
  cut[[3]], base = -55000, exaggeration = 4, altitude = 23,
  strata = list(contacts = cut[[6:9]], colours = pal)
)
print(section)
```

Try changing the southern edge from 1,494,000 to 1,650,000 m. Which steps persist across both sections? The two profiles below the original map remain tied to the seismic stations.
