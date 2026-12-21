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

## Symbol boundaries and Bézier paths

[![Direction marks on straight segments, two return paths and an S-shaped curve connecting transparent symbols](img/bezier-links.png)](gallery/bezier-links.html)

[PDF](print/bezier-links.pdf) · [SVG](print/bezier-links.svg) · [R script](code/bezier-links.R)

A circle and a diamond of the same nominal size have different outlines. With [zmark()](reference/zmark.html), give the points and the arrow the same endpoint coordinates. The arrow now stops at the diamond, even when the fill is transparent. The order in which you add the marks is immaterial for calculating the join.

```r
library(zplot)

p <- zplot(volcano, cmap = "forest") |>
    zmark(c(10, 45), c(25, 65), pch = c(21, 23), size_mm = 6,
          fill = NA, colour = "white")
zmark(p, 10, 25, "arrows", 45, 65, bend = 35, colour = "white")
```

The sign of `bend` sets the side of the curve. Looking towards the destination, a positive angle turns left and a negative angle turns right. For an S-shaped path give the two control points as rows of a matrix. The first row controls the departure and the second controls the approach. The arrowhead follows the tangent at the symbol boundary.

```r
zmark(p, 10, 25, "arrows", 45, 65, colour = "white",
      control = rbind(c(12, 60), c(43, 30)))
```

Automatic joins apply to planar segments and arrows where the endpoint coincides with a point mark. Supported R symbols are `pch` 0 to 2, 5, 6 and 15 to 25. When several points share a centre, the last supported point sets the boundary. Use `shorten_mm = 0` to draw to the centre. Ordinary data lines retain their course through each observation.

On a map, zplot projects the control points before drawing the Bézier curve. Use these curves for schematic routes and annotation leaders. For a geodesic route, use `path = "geodesic"` without a bend or control points.

## Connect symbols, waves and coils

[![A fish track with open circles, an acoustic signal from a tag to a hydrophone, a coiled lead and a radio link to a shore station](img/connections.png)](img/connections.png)

[Telemetry PDF](print/connections.pdf) · [Complete R script](code/connections.R) · [Gallery example](gallery/connections.html)

The circles on the left show successive positions of a tagged fish. The script draws the circles directly with R’s grid package, so the example specifies the clearances in millimetres. Each circle has a radius of 1.45 mm. Setting `shorten_mm = 1.45` stops the line at each outline and leaves the centre transparent. For symbols of different sizes, give the start and end distances separately, e.g. `shorten_mm = c(2, 3)`. Choose the clearances to suit the symbols. Overlapping clearances leave no line to draw.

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

Widths in the table apply to a Navy time series. Axis, tick and grid widths vary by design.

<!-- widths -->

```r
library(zplot)

pen <- zstrokes("light", line = "heavy", axis = .24,
                cap = "round", join = "round")
series <- zplot(as.numeric(time(lynx)), as.numeric(lynx), type = "line",
                strokes = pen) |> zlabels(xlab = "Year", ylab = "Lynx pelts")
series
```

[![Light, standard and heavy strokes on the same lynx series and map of southern Africa](img/stroke-profiles.png)](gallery/stroke-profiles.html)

A flat cap (`"butt"`) stops at the endpoint. Both `"square"` and `"round"` extend half a stroke width beyond the endpoint. At corners, `"mitre"` gives a pointed join, `"bevel"` cuts across the corner and `"round"` rounds the corner. Shortened connectors have flat ends.

[Compare caps and joins in the PDF](print/stroke-details.pdf) · [R script for the series and map](code/stroke-profiles.R)

## Scientific labels and units

[![The minimum and daily range of simulated dissolved oxygen concentration in serif and sans serif type](img/math-labels.png)](gallery/math-labels.html)

[PDF](print/math-labels.pdf) · [SVG](print/math-labels.svg) · [R script](code/math-labels.R)

Use [zlabel()](reference/zlabel.html) for chemical formulae and units. In `"O_2"` the 2 is a subscript. In `"mg L^-1"` the power of −1 applies to the litre. Unit symbols remain upright in the selected font.

```r
library(zplot)

zplot(1:5, c(8, 7, 6, 5, 4)) |>
  zlabels(xlab = zlabel("Time", "h"),
          ylab = zlabel("Dissolved O_2", "mg L^-1"))
```

For Greek letters, italic variables or fractions you can supply an R mathematical expression, e.g. `zlabel(expression(Delta*T), "degC")`. The labels are measured on the output device. Installed fonts can differ between computers. A label controls the displayed text only. Use `zdeclare()` to record the units of the measurements.

## LaTeX maths

[![Simulated tidal elevation at two stations with a phase difference of one sixth of a cycle](img/latex-maths.png)](gallery/latex-maths.html)

[PDF](print/latex-maths.pdf) · [SVG](print/latex-maths.svg) · [R script](code/latex-maths.R)

For this example and the patterned fills below, install the [release](design.html#installation). The optional **latex2exp** package converts LaTeX notation to R mathematical expressions. You can use fractions and Greek letters without installing TeX. Run `latex2exp::latex2exp_supported()` to check which commands are available.

Use [ztex()](reference/ztex.html) to mix ordinary text and maths. Enclose the maths in dollar signs. R raw strings preserve the backslashes in commands such as `\eta` and `\frac`.

```r
library(zplot)
phase <- seq(0, 2*pi, length.out = 121)
zplot(phase, sin(phase)) |>
    zlabels(title = ztex(r"(Tidal elevation $\eta$)"),
            xlab = ztex(r"(Phase $\theta$ (radians))"),
            ylab = ztex(r"($\eta$ (m))")) |>
    zaxes(xticks = (0:2)*pi,
          xlabels = ztex(c("0", r"($\pi$)", r"($2\pi$)"))) |>
    zmark(pi/2, .6, "text", size = 10,
          text = ztex(r"($\theta = \frac{\pi}{2}$)"))
```

Use one label per tick position on either axis. In the [two-station example](gallery/latex-maths.html), the legend gives the phase at each station. Pass the labels to [zgroups()](reference/zgroups.html) in the same order as the colours. The group names in the data stay unchanged.

For a station label with an automatic position, use [znames()](reference/znames.html). When you label a point, zplot allows space for both the symbol and the expression on the output device. A leader starts at the outline of a closed symbol at the same coordinates. If you choose a fixed offset, check the label position against nearby points and lines.

## Patterned fills

[![Hatched circles, dotted squares and cross-hatched diamonds for simulated kelp blade lengths, with corresponding bars and box plots](img/texture-fills.png)](gallery/texture-fills.html)

[PDF](print/texture-fills.pdf) · [SVG](print/texture-fills.svg) · [R script](code/texture-fills.R)

[zplot 2.1.0.9033](design.html#installation) includes [ztexture()](reference/ztexture.html). Use the same texture for a group wherever the group appears. In the kelp example, dots identify blades from 5 m depth in all three panels. The symbols in the legend have the same size and pattern as the points in the graph.

```r
library(zplot)
patterns <- list(ztexture("hatch", angle = 45),
                 ztexture("dots", spacing_mm = 1.25, size_mm = .44),
                 ztexture("cross", spacing_mm = 1.7, width_mm = .13))
zdistribution(iris$Sepal.Length, "box", iris$Species,
              colour = "#183C46", pattern = patterns)
```

Use factor order for [bars, boxes and violins](reference/zdistribution.html). In a histogram you can set a pattern for each bin. For a single symbol, rectangle or polygon, pass the pattern to [zmark()](reference/zmark.html). Try `pattern = ztexture("hatch", angle = 0)` for horizontal lines or `angle = 90` for vertical lines.

Spacing and line width refer to millimetres on the page. For dots, `size_mm` sets the diameter. To retain a plain fill in one group, use `"none"` for that group.

## Join lines to symbols

[![The same simulated temperature curves with the lines crossing the centres on the left and ending at the symbol outlines on the right](img/marker-joins.png)](gallery/marker-joins.html)

[180 mm PDF](print/marker-joins.pdf) · [SVG](print/marker-joins.svg) · [R script for both widths](code/marker-joins.R)

[zplot 2.1.0.9033](design.html#installation) lets you choose where a line ends at each symbol. Look at the hatched diamonds. On the left, the line crosses the hatching. On the right, the line ends at the diamond outline. The grid remains visible through the transparent centres in both panels.

For a dense record, choose how frequently to draw a symbol with [zgroups()](reference/zgroups.html). In the [temperature example](gallery/marker-joins.html) the line follows simulated measurements at 15-minute intervals. With `marker_every = 12`, the symbols appear three hours apart. After a missing value or a time break, the count starts again. The first and last observations of each continuous run always have a symbol.

```r
library(zplot)
hour <- seq(0, 24, by = .25)
temp <- 18 + 1.5 * cos(2*pi*(hour - 15)/24)
zplot(hour, temp, group = rep("Surface", length(hour))) |>
  zlabels(xlab = "Hour of day", ylab = zlabel("Temperature", "degC")) |>
    zgroups(c(Surface = "#006963"), markers = TRUE, marker_every = 12,
            symbols = 21, fill = NA, size_mm = 4.7, marker_gap_mm = 0)
```

The default `marker_gap_mm = "through"` connects the centres. Zero joins the line to the middle of each outline stroke. A positive gap leaves extra space along the curve, measured in millimetres on the page. For a dashed line, the dash sequence starts again after each outline join. Crosses and asterisks retain the central connection.

### A single journal column

[![Simulated records at two depths with a 0.35 mm gap between each symbol and the curve](img/marker-joins-85.png)](print/marker-joins-85.pdf)

[85 mm PDF](print/marker-joins-85.pdf) · [SVG](print/marker-joins-85.svg) · [PNG](img/marker-joins-85.png)

At 85 mm, the open circles and hatched diamonds distinguish depths in grey. The nominal symbol size stays at 4.7 mm. The 0.35 mm gap applies to the legend samples as well as the curves.

To use outline joins in new panels, add `marker_gap = 0` to your [zstrokes()](reference/zstrokes.html) settings in `.Rprofile`. A value supplied to `marker_gap_mm` in `zgroups()` takes precedence for that panel.

## Set personal defaults

Use [zplot 2.1.0.9033](design.html#installation) for these examples. After installation, add the following lines to your `.Rprofile` to use serif lettering, lighter ticks on all four sides and curved arrowheads in new panels.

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

Navy uses sans serif lettering and a black data line. Crimson and Graphite use the same line and tick lengths with different axis colours. On paper, ticks extend 1.15 mm inwards on all four sides and 1.15 mm outwards on the bottom and left. Both lengths match the ticks in Corners. An explicit direction replaces the default tick arrangement. Labels stay outside the frame. Use `tick_length` and `tick_gap` for the tick length and the space before the labels, both in millimetres. Map borders and colour bars have separate controls.

Each panel stores the settings in use when you create the panel. To change one figure while keeping your personal defaults, supply the font and stroke settings to [zfigure()](reference/zfigure.html).

```r
library(zplot)

p <- zplot(1:6, c(2, 4, 3, 5, 4, 6))
zfigure(p, family = "sans",
        strokes = zstrokes("light", tick_direction = "out"))
```

For more details, see [zstrokes()](reference/zstrokes.html), [zmark()](reference/zmark.html) and [zstyle()](reference/zstyle.html). For lettering along a contour, see [Table Mountain and Devil’s Peak](gallery/cape-relief.html).
