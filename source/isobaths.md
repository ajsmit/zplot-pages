## How much detail belongs on a smaller sheet?

The colour boundaries mark depths of 200, 500, 1,000, 2,000, 3,000, 4,000 and 5,000 m below the EGM2008 geoid. The deepest colour includes depths of 5,000 m and greater. Each interval occupies the same width in the key, even where successive breaks differ by hundreds of metres.

We use the same [NOAA ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) depth grid and [USGS land polygons](https://doi.org/10.5066/P9YWXT41) as the [shaded relief sheet](hawaii-depth.html). Compare the two treatments near the steep slopes east of Hawaiʻi. The grid spacing is 500 m. Both maps are for regional study only.

## Choose the depth convention before drawing

The prepared grid contains positive depths in metres. Supply `positive = "down"` explicitly. If your source contains signed elevations, choose `positive = "up"`. The function masks elevations above zero and converts the remaining elevations to depths. Where dry land lies below the reference, apply a separate water mask before plotting.

```r
sea <- zplot(depth, aspect = "equal") |>
  zdepth_bands(c(200, 500, 1000, 2000, 3000, 4000, 5000),
    datum = "EGM2008", positive = "down", index = c(1000, 3000, 5000))
```

The script below uses **sf**, **terra**, **digest** and **isoband**. It downloads the prepared grid and polygons. Use [zdepth_bands()](../reference/zdepth_bands.html) to specify the breaks once for both the filled areas and the isobaths. Values equal to a break belong to the deeper interval. A profile taken from this panel inherits its depth reference. When adding [measured soundings](tybee.html), check the vertical datum of each source before combining measurements.

## Compare the same coastline on two sheets

Open the [A3 map](../print/isobaths.pdf) and the [A4 map](../print/isobaths-A4.pdf) at actual size. The map scales are 1:1,000,000 and 1:1,600,000 respectively. Both use a shoreline tolerance of 0.14 mm on paper. At these scales the corresponding distances on the projected grid are 140 m and 224 m.

```r
rbind(A3 = proof$coastlines, A4 = second$coastlines)
```

The `original` column counts vertices in the supplied geometry. The `drawn` column counts vertices after simplification. Each export starts from the same polygons, so exporting the smaller sheet first leaves all the original detail available for a larger map. The tolerance controls the drawing. It gives no estimate of the positional uncertainty of the shoreline.

For adjacent geological units, preserve the shared contacts. Use [zgeneralise()](../reference/zgeneralise.html) on the coverage before assigning fills to the separate units.
