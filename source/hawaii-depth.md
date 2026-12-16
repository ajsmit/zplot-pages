## Which way does the seabed slope?

Find the channel between Maui and Hawaiʻi. The contours join places at the same depth. Trace the 1,000 m line around the islands, then compare the spacing with the contours off the southern tip of Hawaiʻi. Where neighbouring contours lie close together, the seabed slopes more steeply.

Depth increases downwards. If we use depth as elevation, we illuminate the opposite sides of ridges and troughs. Try changing `positive = "down"` to `"up"` in the script. The light changes direction across each slope, while the isobaths stay in place. Restore the depth convention before exporting your map.

<figure><a href="../img/hawaii-depth-detail.png"><img src="../img/hawaii-depth-detail.png" alt="Isobaths south-east of Hawaiʻi at 250 m intervals. Curved labels follow the 1,000 m index contours."></a><figcaption>Isobaths south-east of Hawaiʻi at 250 m intervals. Curved labels follow the 1,000 m index contours.</figcaption></figure>

## Where can a label fit?

Inspect `report` after running the script. Compare the number of labels placed at each depth with the reasons for skipping a contour. A short loop around a seamount may have too little room for a number. A bend may be too sharp for the letters to follow. The contour remains visible in both cases.

The final check requires at least one label at each depth from 1,000 to 5,000 m in steps of 1,000 m. Try reducing the page size with a proportionate change in scale. Which depth loses the most labels?

## How much detail can we infer?

We use [NOAA ETOPO 2022](https://www.ncei.noaa.gov/products/etopo-global-relief-model) surface elevations at 15 arc seconds. The preparation script resamples the grid in Universal Transverse Mercator (UTM) zone 5N by bilinear interpolation. We reverse the sign and retain positive depths relative to the EGM2008 geoid. Each 500 m cell spans half a millimetre at the printed scale. A higher export resolution gives smoother lettering and lines. The depth estimates still represent the same grid.

We multiply slopes by four for illumination. The colour key shows the palette before shading. For a depth estimate, check the labelled contours or query the grid directly. Close to shore, the gridded zero level can differ from the mapped coastline. Use this regional map for teaching and research. Navigation requires a hydrographic chart.

The land outlines come from the [USGS geological database](https://doi.org/10.5066/P9YWXT41) accompanying [Sherrod and colleagues' geological map](https://doi.org/10.3133/sim3143). Compare the [geological sheet](hawaii-geology.html) to locate each volcanic region.

## Reproduce the sheet

Install zplot, sf, terra and digest. Run the R script in a writable folder. The script checks the SHA-256 digest of the prepared archive before extraction. To repeat the spatial processing, run the preparation script in an empty folder, then run `Sys.setenv(ZPLOT_HAWAII = getwd())` in the same R session before plotting. Print the PDF at actual size on A3 paper.

Explore both datasets along [a surface profile across Hawaiʻi](hawaii-profile.html).
