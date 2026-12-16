## Follow a section from west to east

The outcrops, terrain and logs are simulated. Start with B2. Its collar lies 6 m north of the dashed section line. The hole inclines to the west, so positions deeper in the log appear farther left in the section. The 10 m corridor includes observations on either side of the line.

The map and section use the same local grid in metres. The section begins at the western edge of the map and follows the easting axis. On a bent route the horizontal axis would instead give cumulative distance along the route.

## Distinguish strike from dip

Strike is the bearing of a horizontal line in the plane. Under the right-hand rule the plane dips to your right when you face along strike. The short tick on the bedding symbol points down dip. The number gives the dip angle from horizontal in degrees. The chevron distinguishes foliation. Horizontal bedding has no unique strike, and vertical bedding has no unique down-dip side.

Try drawing the second bedding observation using either bearing. The two calls give the same orientation on a fresh map panel.

```r
zsymbol(base_map, 125, 47, "bedding", strike = 22, dip = 32, size = 7, key = TRUE)
zsymbol(base_map, 125, 47, "bedding", dip_direction = 112, dip = 32, size = 7, key = TRUE)
```

Run the complete script below to create `base_map`. Use the same north reference for all bearings. If you supply both bearings, zplot checks their agreement. The [USGS geological symbol reference](https://ngmdb.usgs.gov/fgdc_gds/geolsymstd/downloadbytheme.php) illustrates the wider range of geological symbols used in field mapping.

## Keep the logs separate

Each named survey starts at the collar elevation calculated from the simulated terrain. Measured depths increase along the hole. Supply a hole identifier with each interval and structural observation. B1 has a gap from 78 to 85 m. The thin line shows the borehole path across the gap. The coloured intervals end where the logged material ends.

```r
section$structures[, c("hole", "depth", "offset", "inside", "dip", "apparent_dip")]
```

The outcrop measurements and the measurements down the holes represent different observations. The section uses only the latter for the red traces. Try changing `corridor` from 10 to 5 m in the script. Check the `inside` column for B2 and compare the new section with the original drawing.

For a measured example, use the [Machiasport acoustic televiewer log](machiasport.html). There the elevations come from published vertical depths.
