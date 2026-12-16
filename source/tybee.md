## Which depths did the surveyors measure?

Look at the dark channel. The numbers mark individual soundings. The blue shading gives estimated depths between observations, and the thin lines follow the 2, 5, 8 and 11 m contours of the grid. Both use metres below mean low water. The survey dates from 1974. Use this historical example for scientific illustration only. Never use the map for navigation.

The complete script downloads [NOAA survey H09459](https://www.ngdc.noaa.gov/nos/H08001-H10000/H09459.html) and checks the file against its SHA-256 checksum. You'll need **sf** and **digest**. Keep the original line number as an identifier so you can trace any printed value to the survey file.

## Separate the observations from the grid

The [HYD93 format](https://www.ngdc.noaa.gov/mgg/dat/geodas/docs/hyd93.htm) stores depths as tenths of a metre. We retain depth records with cartographic code 711. The [file documentation](https://data.ngdc.noaa.gov/platforms/ocean/nos/coast/H08001-H10000/H09459/GEODAS/H09459_h93.htm) distinguishes the original survey datum from the North American Datum of 1983 used for the archived positions. Transform the archived coordinates to Universal Transverse Mercator zone 17N (EPSG 26917) before measuring distances in metres.

The rectangle spans 3 km from west to east and 2.1 km from south to north. It contains 2,035 soundings. To estimate a depth at each grid centre, we weight observations within 112 m by inverse distance raised to the power 1.5. The grid spacing is 20 m. Where positions coincide, we use their mean for interpolation and retain the separate records for labelling. A finer grid cannot add information between survey lines. Try reducing the search radius and look for gaps in coverage.

## Compare the printed sizes

Run the script below, then compare two proofs. The check records where each number would appear without writing a file.

```r
coverage <- function(width, height) {
  proof <- zsave(map, "proof.pdf", width, height, layout_report = "check")
  with(proof$soundings, table(status, reason))
}
coverage(90, 100)
coverage(180, 160)
```

The type size and 11 mm separation stay fixed on paper. By default, [zsoundings()](../reference/zsoundings.html) considers shallower observations first. If a number would cross a contour or another reserved feature, the record remains in the report. Its position stays fixed. To prioritise particular surveys, supply a numeric priority per observation. Larger values take precedence.

## Choose the area to enlarge

[zenlarge()](../reference/zenlarge.html) tries up to four areas with many omitted labels. Each trial uses the intended paper size. Compare the number of newly visible records with the number lost when the frame displaces labels. Counts refer to distinct observations across the two panels. Several observations may have the same depth.

```r
plan$candidates
area <- zenlarge(map, 210, 345,
  x = c(514700, 515660), y = c(3544310, 3544980)
)
area$candidates
```

We chose a rectangle across both slopes of the channel. Inspect the bounds in metres before setting `approve = TRUE`. To find a printed depth in the source data, match its identifier in `proof$soundings` to `d$id`. The same record can appear in both panels. Font metrics vary by device, so check the final PDF separately from the screen image.

[Download the PDF placement report](../code/tybee.csv) to compare the two panels by identifier. The report contains one row per observation per panel. The coordinates `x_mm` and `y_mm` give positions relative to the lower left of each plotting area.

```r
shown <- subset(proof$soundings, status == "placed")
table(shown$panel)
length(unique(shown$id))
```
