## Can you follow the same depth interval on a smaller map?

Open the [A3 sheet](../print/seabed.pdf) and the [A4 sheet](../print/seabed-A4.pdf) at actual size. Follow the 3,000 m isobath east of Hawaiʻi. Both maps show the same colour boundaries, but the A3 sheet includes an intermediate line every 500 m.

The script uses the prepared [NOAA ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) grid from the [depth bands example](isobaths.html). The projected cells measure 500 m on each side. The [land polygons](https://doi.org/10.5066/P9YWXT41) come from the US Geological Survey. Install **sf**, **terra**, **digest** and **isoband** before running the script. Keep the prepared ZIP file in your working directory to repeat the exercise offline.

## Choose colours and lines separately

The colour transitions at 250 and 750 m bracket the 500 m isobath. You can follow the line within a colour interval even where the slope changes. In [zdepth_bands()](../reference/zdepth_bands.html), supply the colour boundaries as breaks, all line depths as contours and the labelled subset as index depths.

## Illuminate one surface from several bearings

Light comes from 265°, 305° and 345° clockwise from grid north. For each cell, zplot calculates the slope from neighbouring depths and averages the illumination from the three directions. Each direction contributes equally. Where the local slope faces away from a light source, the contribution from that direction falls to a minimum of zero.

Try changing the bearings to 85°, 125° and 165°. The shadows change sides. The colour bands and the samples in a depth profile stay fixed. The sixfold exaggeration applies only to the slopes used for shading. On the PDF, the transparent shading overlays the vector bands. The lines and lettering remain separate.

## Set a scale limit for the intermediate lines

The A3 scale is 1:1,000,000. We chose a maximum denominator of 1,200,000 for intermediate contours. The A4 scale is 1:1,600,000, so only the index contours remain. Inspect the report after drawing the smaller sheet.

```r
subset(reduced, reason == "map scale")
```

Each omitted level appears once. A short fragment or a crowded bend can also prevent a label from fitting on a line that remains visible. Compare the reasons in the two reports before increasing the label size.
