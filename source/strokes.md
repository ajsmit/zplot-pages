## Choose an arrowhead

A terminal arrow marks a destination. Along a fish track, a direction mark between observations leaves both positions visible. Compare the same shape at the end of a straight line and at three positions along a curve. Each sample was drawn in R with zplot.

<!-- sample -->

The default `"stealth"` head has a recessed back edge. Choose `"triangle"` for a flat back, `"open"` for straight wings or `"curved"` for flared wings. The two open heads use the colour of the line. Set `fill = NA` to draw an outline around a stealth or triangular head.

[![Four arrowheads at the end of a straight line and along a curve, in light, standard and heavy weights](img/arrow-shapes.png)](img/arrow-shapes.png)

[Comparison PDF](print/arrow-shapes.pdf) · [R script](code/arrow-shapes.R) · [Arrow geometry compared with PGF/TikZ](print/arrow-comparison.pdf)

## Mark direction along a path

The first and last positions of a survey can both be important. In this example the white marks show the direction of travel along an illustrative transect across the Mount Eden elevation grid supplied with R.

```r
library(zplot)

p <- zplot(volcano, cmap = "forest", strokes = zstrokes(head = "curved"))
track <- zmark(p, c(8, 16, 22, 48), c(12, 42, 56, 69), "line",
               arrow_at = c(.25, .75), colour = "white")
track
```

The arrow tips lie a quarter and three quarters of the way along the line. zplot measures distance on the page after projection. Adding extra points along a straight section leaves both arrows in place. If a gap splits the line, zplot uses the longest connected section. With `"segments"`, the same fractions apply to each segment.

Use values strictly between 0 and 1 for `arrow_at`. To put an arrow at the destination, use `"arrows"`. A local `head` setting overrides the panel choice. Here the shaft is 0.4 mm wide and the head is 3 mm long.

```r
zmark(p, 8, 12, "arrows", 48, 69, head = "open",
      width_mm = .4, size_mm = 3, colour = "white")
```

Without `size_mm`, the head grows with the width of the shaft. Short arrows have smaller heads to fit the available space.

## Connect symbols, waves and coils

[![A fish track with open circles, an acoustic signal from a tag to a hydrophone, a coiled lead and a radio link to a shore station](img/connections.png)](img/connections.png)

[Telemetry PDF](print/connections.pdf) · [Complete R script](code/connections.R) · [Gallery example](gallery/connections.html)

The circles on the left show successive positions of a tagged fish. Each circle has a radius of 1.45 mm. Setting `shorten_mm = 1.45` stops the line at each outline and leaves the centre transparent. For symbols of different sizes, give the start and end distances separately, e.g. `shorten_mm = c(2, 3)`. Choose the clearances to suit the symbols. Overlapping clearances leave no line to draw.

The orange wave represents a signal and the blue coil represents a cable. Use plain lines between measurements, since extra oscillations could suggest variation in the observations. The following code saves the three connectors in `links.png` in your working directory.

```r
library(zplot)

blank <- zplot(matrix(1, 40, 100), cmap = c("white", "white"),
               limits = c(0, 1), aspect = "equal")
links <- blank |>
    zmark(10, 31, "segments", 90, 31, head = "curved",
          arrow_at = .58, shorten_mm = 1.45, colour = "#08786F") |>
    zmark(10, 20, "segments", 90, 20, decoration = "wave",
          amplitude_mm = 1, pitch_mm = 4.5, colour = "#CA551F") |>
    zmark(10, 9, "segments", 90, 9, decoration = "coil",
          amplitude_mm = 1.5, pitch_mm = 2.45, colour = "#335E91")
fig <- zcompose(links, function(p, dpi) zdraw(p, dpi, bare = TRUE))
zsave(fig, "links.png", 140, 56, dpi = 200)
```

The amplitude is the height above the centreline. The pitch is the target spacing between successive peaks. zplot fits whole cycles between short straight ends. If the segment is too short for a cycle, the line stays straight.

Clearances apply to planar segments and arrows. Use waves and coils on planar segments without direction marks. On a projected map, you can put a direction mark on a geodesic line with `path = "geodesic"` and `arrow_at = .5`.

## Balance stroke weights

A fine grid keeps the measurements visible. If the data line needs more emphasis, change `line` alone. The other widths retain the selected weight. These widths are in millimetres on the exported page.

<!-- widths -->

```r
library(zplot)

pen <- zstrokes("light", line = "heavy", axis = .24,
                cap = "round", join = "round")
series <- zplot(as.numeric(time(lynx)), as.numeric(lynx),
                xlab = "Year", ylab = "Lynx pelts", strokes = pen)
series
```

[![Light, standard and heavy strokes on the same lynx series and map of southern Africa](img/stroke-profiles.png)](gallery/stroke-profiles.html)

A flat cap (`"butt"`) stops at the endpoint. Both `"square"` and `"round"` extend half a stroke width beyond the endpoint. At corners, `"mitre"` gives a pointed join, `"bevel"` cuts across the corner and `"round"` rounds the corner. Shortened connectors have flat ends.

[Compare caps and joins in the PDF](print/stroke-details.pdf) · [R script for the series and map](code/stroke-profiles.R)

## Set personal defaults

Use [the development version of zplot](design.html#installation) for these examples. After installation, add the following lines to your `.Rprofile` to use serif lettering, lighter ticks on all four sides and curved arrowheads in new panels.

```r
options(
  zplot.family = "serif",
  zplot.strokes = zplot::zstrokes(
    "standard", tick = "light", head = "curved",
    tick_direction = "in", mirror_ticks = TRUE
  )
)
```

[![The same three orange trees with sans serif lettering and outward ticks on the left, serif lettering and inward ticks on the right](img/type-ticks.png)](gallery/type-ticks.html)

[Fonts and ticks PDF](print/type-ticks.pdf) · [R script with matching symbols in the legend](code/type-ticks.R)

The package defaults are `"sans"`, `tick_direction = "out"` and `mirror_ticks = FALSE`. Labels stay outside the frame. Use `tick_length` and `tick_gap` for the tick length and the space before the labels, both in millimetres. Map borders and colour bars have separate controls.

Each panel stores the settings in use when you create the panel. To change one figure while keeping your personal defaults, supply the font and stroke settings to [zfigure()](reference/zfigure.html).

```r
library(zplot)

p <- zplot(1:6, c(2, 4, 3, 5, 4, 6))
zfigure(p, family = "sans",
        strokes = zstrokes("light", tick_direction = "out"))
```

For more details, see [zstrokes()](reference/zstrokes.html), [zmark()](reference/zmark.html) and [zstyle()](reference/zstyle.html). For lettering along a contour, see [Table Mountain and Devil’s Peak](gallery/cape-relief.html).
