## What do the four depths mean?

The US Geological Survey reported observations from an acoustic televiewer in borehole C-501 near Machiasport, Maine. We selected the four rows marked “Fracture” in [Table 5G–1 of Appendix 5](https://pubs.usgs.gov/sir/2009/5120/pdf/Appendixes%201-6_individual/sir2009-5120_apx05.pdf#page=43). The table lists minor and partial fractures separately. The selection serves to illustrate projection, so the spacing between these four marks gives no estimate of fracture frequency.

The borehole inclines 38° from vertical towards a bearing of 77° east of true north. The labels give distance down the borehole from the top of the casing. The vertical axis gives elevation relative to land surface at the collar. A fracture 5.30 m down the hole lies 11.10 feet (3.38 m) below ground.

## Reconcile the vertical references

The casing extends 3.3 feet above ground. Multiply the reported vertical depths by 0.3048 to convert feet to metres. Add the height of the casing because [zborehole()](../reference/zborehole.html) expects true vertical depth below the start of the survey. The script checks the elevation of every plotted observation against the published depth below ground.

Between consecutive observations we approximate the borehole by a straight segment with a bearing of 77°. The segment length and reported vertical drop determine its horizontal extent. The horizontal positions depend on that approximation. The trace ends at the last selected observation.

## Project a fracture onto the section

Follow the uppermost red line from left to right. It rises slightly even though the measured dip is 23°. The fracture dips towards 184°, whereas the section runs towards 77°. Only the component of the slope along the section appears in the drawing.

```r
with(s, data.frame(depth, dip, dip_direction, bearing, apparent_dip))
```

A positive apparent dip slopes down to the right. A negative value slopes up to the right. The plot uses equal horizontal and vertical scales. Each short line is 1.45 m long for visibility and indicates only local orientation. Fracture extent remains unknown.

To reverse the direction of view, use `route[2:1, ]` as the section in the survey call and rebuild the section. Compare the signs of the apparent dips and the unchanged elevations. The [simulated survey](field-section.html) extends the same procedure to several boreholes.
