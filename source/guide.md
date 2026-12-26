## Start with R

If you have a local copy of the repository, run `R CMD INSTALL .` in a terminal. You will need **Rcpp** and the tools for compiling R packages. If you have access to the private repository, you can also install **zplot** from GitHub.

```r
remotes::install_github("ajsmit/zplot", ref = "v2.1.0.9038", upgrade = "never")
library(zplot)

zplot(volcano, contours = c(120, 150, 180), cmap = "forest") |>
  zlabels(label = "Elevation (m)")
```

To revise the wording, keep the field and change only the labels you need.

```r
hill <- zplot(volcano) |> zdeclare(units = "m")
hill |>
  zlabels(title = "Maunga Whau", subtitle = "Elevation above sea level",
          xlab = "Column", ylab = "Row", source = "Source: R datasets, volcano")
```

Use [zlabels()](reference/zlabels.html) for titles and the source credit. Use [zaxes()](reference/zaxes.html) for tick positions and the text beside each tick. [Lesson 1](tutorials/t01.html) shows how to check the position of the summit.

The columns of a matrix run along the *x* axis and the first row is at the bottom. To show real positions, supply a named list with the coordinates of the cell centres, in the same order as the dimensions of the array.

```r
sites <- zplot(iris, "Sepal.Length", "Petal.Length", group = "Species") |>
  zlabels(xlab = "Sepal length (cm)", ylab = "Petal length (cm)")
sites
```

If you supply a data frame, **zplot** draws a scatter plot. Use `type = "line"` to join the observations in the order of the rows. The line is broken wherever a measurement is missing.

![Iris dimensions by species and a daily ozone series with gaps](img/observations.png)

## Four views of ocean temperature

Select a coordinate with `at` or a position with `index`. In the monthly Global Ocean Data Assimilation System (GODAS) example, each selection leaves one or two axes to draw. The example requires **rzarr** and **ncdf4**. With **ncdf4** alone, try the [simulated NetCDF exercise](code/first-netcdf.R) first.

```r
file <- rzarr::zarr_example_netcdf("profiles")
temperature <- function(...) zplot(file, variable = "temperature", index = list(...))
map <- temperature(time = 1, depth = 1)
section <- temperature(time = 1, lon = 2)
profile <- temperature(time = 1, lon = 2, lat = 3)
series <- temperature(depth = 1, lon = 2, lat = 3)

february <- temperature(time = 2, depth = 2)
station <- temperature(depth = 2, lon = 3, lat = 4)
celsius <- function(p) zconvert(p, "degC", function(k) k - 273.15)
zfigure(celsius(map), celsius(february), share = TRUE)
zdescribe(celsius(station))
```

In the development source you can mark the meridian and station from their recorded selections. The map and depth section share January, while the series spans the year. Use `caption = TRUE` for the coordinates common to a group of panels. Compare the ranges before choosing a shared bar. Separate bars show the small horizontal gradient near the surface. A shared bar permits a direct comparison with water at depth.

```r
marked <- map |> zmark(section, type = "line", colour = "white") |>
    zmark(profile, colour = "black", fill = "white", size_mm = 3)
pair <- zfigure(marked, section, ncol = 2, caption = TRUE)
lapply(zdescribe(pair)$views, function(v) v$scale_counts)
zfigure(marked, section, ncol = 2, share = TRUE, caption = TRUE)
```

For an oblique section, give the longitude and latitude of each station in travel order. Keep the same date across depth levels. For longitude and latitude the distances follow great circles between successive stations. Supply `bottom` in depth units to mask observations below the seabed. A missing bottom depth excludes the column.

```r
stations <- data.frame(station = c("A", "B", "C"), x = c(12.5, 13.5, 14.5),
                       y = c(-34, -33, -32))
route <- ztransect(file, stations, variable = "temperature", index = list(time = 1))
route$transect
survey <- zfigure(zmark(map, route, type = "line", colour = "white"), route,
                  ncol = 2, caption = TRUE) |> zstyle("Navy")
paper <- zformat("A4", span = 2)
check <- zsave(survey, "survey.png", format = paper, layout_report = "check")
check$scales
zproof(survey, paper)
zsave(survey, "survey-slide.png", format = zformat("slide"), output = zoutput("compact"))
s <- zexplore(map, data = file) |> zaction("select", x = 13.5, y = -33)
zviews(s)
```

![January temperature at 5 m, a section along the white line, a depth profile and monthly means in 2020. The circle marks Argo float 3901903. Orange points show observations from cycle 112 on 2 January. Grey cells indicate missing values.](img/grammar.png)

The [complete example](data/ocean.R) compares the Argo cast with the GODAS cell containing the station. The script converts the adjusted float measurements to potential temperature at zero sea pressure. The model values represent a month and an area. The float sampled one water column on one day. Data assimilation may include observations from the float, so the comparison cannot establish independent model accuracy. The [Argo data programme](https://doi.org/10.17882/42182) provides the float observations.

### Select a station or a section

With a labelled array, `at = list(lon = znear(18.05, 0.1))` selects the nearest longitude within 0.1°. A tie needs an explicit choice. Use `index = list(lon = 51)` for the 51st column, equivalent to position 50 in Python. Leave time free for a series. Fixing every dimension selects a scalar and the error includes the matched coordinates.

For a matrix of temperatures with time along rows and station along columns, use `zplot(temperature, coords = list(time = dates, site = stations), group = "site")`. A common legend across panels requires the same grouping dimension, levels and styles. Use `zfigure(a, b, ncol = 2, share = "auto")` for compatible series. Use `share = TRUE` to combine colour ranges across fields.

Use the calendar in the source file. In a `noleap` series, 1 March follows 28 February every year. Select a valid date through `at`, or use `index` for a position. For an unpacked 64-bit integer variable without missing codes, use `zplot(store, variable = "count")` with the store path. Selected magnitudes must be below 2^53. Keep identifiers as text with `rzarr::zarr_read(store, "id", int64 = "character")`.

For an ocean model with depth varying along the section, derive height in metres from the model coordinates. Supply salinity, longitude and height as matching matrices. With height positive upwards, the upper 100 m extends from −100 to 0 m.

```r
# Template. Supply three matching matrices.
section <- zmesh(salinity, x = longitude, y = height,
                 registration = "node", interpolate = "linear") |>
  zlabels(xlab = "Longitude (°E)", ylab = "Height (m)")
upper <- zaxes(section, y = c(-100, 0))
```

Cropping leaves all node positions and measurements unchanged. Only nodes on complete triangles determine the colour limits. A node inside a masked hole can remain in the source array without affecting the colours of the surrounding field. For contours of another variable on a different grid, pass the second field to `zisolines()` on its original coordinates. Combining both grids can isolate each observation between missing neighbours, leaving no continuous path for a contour.

## Choose what changes

A coordinate selection identifies observations. A mark can reuse that selection, so `zmark(field, record)` locates the cell that supplied a time series. Use `zaxes()` to change how values are positioned on an axis. Changing from a linear to a logit axis leaves tick arguments in proportions. A colour key describes the relationship between a measurement and its colour. An axis title or a unit printed on a key does not perform a numerical conversion.

A sequence in `at` or `index` repeats a selection. Use `zfigure()` to arrange panels and `zlayout()` for unequal or nested regions. For text, distinguish the anchor in data coordinates from displacement on paper. For example, `offset_mm = c(0, 3)` places a point label 3 mm above its anchor. Existing scripts with `offset = c(0, 3)` still work. For labels on paths the two components denote distance along the path and distance to its left.

For a movie, choose which coordinates or measurements vary and which display conventions stay fixed. A moving grid and an individual colour scale require explicit choices. For a line or scatter sequence, specify both ranges with `zaxes()`. Across frames the samples can change while the bounds, axis transformations and group identities stay fixed. For intermediate divisions on any Cartesian axis, supply `xminor` or `yminor` in the original units. The book development version also checks that field interpolation stays consistent when the frame is drawn again. `zcompose()` provides access to grid for drawings that need separate coordinate systems, including a ruler with data positions along one axis and physical arrow lengths.


## Prepare data, then draw

Every example in the zplot documentation prepares its data with base R and then draws with zplot, in two separate blocks. The two blocks follow different conventions, so each opens with a comment that names the convention.

```r
# Prepare the data (base R). Simulated distances and fluorescence.
set.seed(1)
d <- data.frame(km = sample(0:20), signal = round(runif(21, 1, 4), 2))
d_sorted <- d[order(d$km), ]

# Describe the observations and draw the figure (zplot)
survey <- zdeclare(d_sorted, dataset = "N01", title = "Northern survey",
                   long_name = c(km = "Distance", signal = "Fluorescence"),
                   units = c(km = "km", signal = "relative units"))
summary(survey)
zplot(survey, x = "km", y = "signal", type = "line") |>
  zlabels(title = "Northern transect")
```

In base R a column is written as `d$km`. In zplot a column is named in quotes, as in `x = "km"`, and a bare name such as `x = km` stops with a message unless an R object called `km` holds the name of a column. Keep the data step out of the zplot call, so the table that is drawn has a name you can inspect first.

The pipe `|>` belongs to base R (version 4.1 or later) and needs no package. zplot uses the pipe to pass a stored figure to a later edit, as in `fig |> zmark(...)`. You may prepare data with other packages in your own scripts, since zplot accepts any data frame. The documentation uses base R throughout so that each example runs with zplot alone.

### Keep the units with the observations

Use a stable identifier for the survey. The variable name selects a measurement and `long_name` describes the measurement on the page. The heading of a figure can change without altering any of the source information. `print()` previews the values and `summary()` reports missing values and numeric ranges. If you use dplyr, `dplyr::summarise(survey)` gives the same summary. Select a column in a calculation with the conventions of the package doing the calculation.

#### Temperature change and rate of change

Suppose a sensor recorded water temperature on four dates. The sampling interval changed during the survey. A difference of 6 K over three days represents a mean rate of 2 K per day over that interval. A temperature difference of 1 K is a difference of 1 °C. Only an absolute temperature requires the offset of 273.15.

```r
# Prepare the measurements in base R.
day <- as.Date("2025-01-01") + c(0, 1, 4, 6)
observed <- c(20, 21, 27, 26)

# Describe the record once in zplot.
water <- zdeclare(observed, dataset = "example_station", variable = "temp",
                  long_name = "Water temperature", units = "degC",
                  coords = list(time = day))
summary(water)
change <- diff(water)

# Use elapsed days for the denominator, including the gap.
elapsed <- zdeclare(as.numeric(diff(day), units = "days"), units = "d")
if (requireNamespace("units", quietly = TRUE)) {
    rate <- change / elapsed
    rate <- zdeclare(rate, long_name = "Temperature change per unit time")
    stopifnot(all.equal(as.numeric(rate), c(1, 2, -0.5)))
    p <- zplot(rate, type = "scatter") |> zlabels(title = "Mean rate over each interval")
    print(p)
    record <- zdescribe(p)$views[[1]]$provenance
    print(record$intervals)
    print(record$metadata$history)
}
```

Each rate is plotted at the later observation. The difference between two measurement dates represents the intervening interval. A missing temperature leaves both adjacent differences missing. An absent date lengthens the interval. The end measurements alone cannot establish the daily changes within a gap. With R 4.3 or later you can use `diff(water) / diff(day)` directly. Both forms check the elapsed times against the date intervals recorded by `diff(water)` when the units package is installed.

#### Anomalies calculated outside zplot

The unit alone cannot distinguish a temperature from a temperature anomaly. State `difference = TRUE` when importing a change relative to a baseline. Keep the reference period and the method used to estimate the baseline with the record.

```r
# These example departures refer to a station mean of 288 K.
survey <- data.frame(temp = c(287, 288, 290), anomaly = c(-1, 0, 2))
survey <- zdeclare(survey, units = c(temp = "K", anomaly = "K"),
                   difference = c(anomaly = TRUE))
if (requireNamespace("units", quietly = TRUE)) {
    celsius <- zconvert(survey, c(temp = "degC", anomaly = "degC"))
    stopifnot(isTRUE(all.equal(as.numeric(celsius$temp), c(13.85, 14.85, 16.85))),
              identical(as.numeric(celsius$anomaly), c(-1, 0, 2)))
    summary(celsius)
}
```

The conversion changes the absolute temperatures. A departure of 2 K above the station mean remains 2 °C above the mean. Use separate measurement axes and colour keys for the two quantities. A shared time axis is appropriate when the dates agree.

#### A trend over thirty years

A fitted trend answers a different question. In the following simulation the temperature increases by 0.2 K per decade. The calculation uses elapsed days and defines a decade as ten mean Gregorian years of 365.2425 days. The series includes leap days.

```r
# Simulate and fit the trend in base R.
day <- seq(as.Date("1991-01-01"), as.Date("2020-12-31"), by = "day")
decades <- as.numeric(day - day[1]) / 3652.425
temperature <- 14 + 0.2 * decades
fit <- lm(temperature ~ decades)
slope <- unname(coef(fit)["decades"])
stopifnot(isTRUE(all.equal(slope, 0.2)))

# Describe the fitted quantity separately from the daily observations.
trend <- zdeclare(slope, dataset = "simulated_1991_2020",
                  long_name = "Linear temperature trend", units = "K per decade")
summary(trend)
```

Converting a daily rate to a longer time unit rescales each interval. Estimating a trend uses the series across the study period. For an observed record, document how the analysis treats seasonality, gaps, serial correlation and uncertainty. Keep the fitted model and the calculation script with the figure. zplot cannot reconstruct an external statistical analysis from a vector of coefficients.

#### Transport through a section

A velocity normal to a section can be positive or negative. Multiplying by the corresponding cell area gives the signed volume transport through each cell. Multiplying again by the density gives mass transport. In this illustration, both measurements refer to the same time and the same two cells. The area is in square kilometres and velocity is in metres per second.

```r
if (requireNamespace("units", quietly = TRUE)) {
    cell <- list(cell = 1:2)
    speed <- zdeclare(c(0.4, -0.2), units = "m/s", coords = cell)
    area <- zdeclare(c(1.5, 0.5), units = "km^2", coords = cell)
    density <- zdeclare(c(1024, 1025), units = "kg/m^3", coords = cell)

    volume <- zconvert(speed * area, "m^3/s")
    mass <- zdeclare(volume * density, long_name = "Mass transport")
    stopifnot(isTRUE(all.equal(as.numeric(volume), c(600000, -100000))),
              isTRUE(all.equal(as.numeric(mass), c(614400000, -102500000))))
    summary(mass)
}
```

Check which direction counts as positive and whether the area describes the submerged part of each cell. Unit arithmetic cannot establish either fact. Reversing the recorded cell coordinates on the density vector would stop the multiplication.

#### When the unit is uncertain

An explicit request such as `zconvert(water, "m")` stops because a temperature cannot be converted to a length. For an arithmetic result whose unit cannot be established, zplot warns and omits the old quantity and unit. The affected axis uses `x` or `y`, and an unresolved field uses `Value`. Check the calculation before describing the result with `zdeclare()`. A neutral label permits exploration. Resolve the uncertainty before publication.

A numeric correction such as `water[1] <- 20.2` uses the existing unit. If the replacement has declared units, convert to the unit of the series before assignment. Retain the original observations and the correction script. Base R operations such as `as.numeric()` can discard metadata. Once the attributes disappear, zplot cannot distinguish the result from unlabelled input.

After converting a panel, give later positions in the new unit. The call `zreference(kelvin, 20)` draws a line at 20 K, and a message states the unit of the axis. Convert the threshold first, or write `zreference(kelvin, zdeclare(293.15, units = "K"))` to record the unit and omit the message.

Use `zconvert()` for recognised conversions. For a custom conversion, keep the formula and check known values against an independent reference. A mathematical expression, a station name or a free-text caption can contain statements that zplot cannot verify. A source record preserves the information available to zplot. It cannot establish the correctness of the original metadata or of calculations in other software.

## Add data, edit and compare

`zplot()` produces a complete plot. Print or save the result straight away. The data determine the default geometry, axes and guides. Two free array dimensions give a field. One free dimension or one vector gives a line, and two vectors or two columns give a scatter plot, or a line against dates. Supply scientific units when the source lacks that information.

```r
p <- zplot(cars, "speed", "dist")
p
styled <- p |> zmark(pch = 22, size_mm = 3, fill = "white") |>
  zmark(colour = "navy") |>
  zaxes(xticks = seq(5, 25, 5))
zfigure(p, styled, ncol = 2)
```

### Revise a figure in R

`zplot()` draws a complete plot. Keep the instructions in your R script. If you want to move a station marker, change the coordinates in the call that added the marker and rerun the script. To compare two presentations of one field, assign the field once and start both versions from that object.

```r
hill <- zplot(volcano) |> zdeclare(units = "m")
hill
labelled <- hill |>
  zlabels(title = "Maunga Whau", subtitle = "Elevation on a 10 m grid",
          xlab = "Column", ylab = "Row", label = "Elevation",
          caption = "Cell colours show elevation in metres.",
          source = "Source: R datasets, volcano")
labelled
labelled |> zlabels(subtitle = NULL) |> zaxes(xticks = c(10, 30, 50))
```

The subtitle gives context above the plot. The caption describes the figure below the axes and the source credit appears at the lower right. `zlabels()` changes only the text you specify. `zaxes()` controls the tick positions and tick labels. Use `zconvert()` for a change of units because the values must change as well. A printed credit leaves the source record in `zdescribe()` unchanged.

Give a whole figure a title with `zlabels(fig, title = "Survey")`. Supply `panel = 2` to title just the second panel. For several changes to the same view use `ztarget()`, or revise the panel before arranging the figure.

For a single scatter series, `zmark()` changes the existing points. The second call keeps the size and fill. On a line plot, `zmark(type = "line", width_mm = 0.5)` changes the stroke and `zmark("points")` adds symbols. Use `zgroups()` for grouped series. Coordinates supplied explicitly create an independent mark that you can change with `zmark(mark = 1, ...)`.

```r
day <- as.Date("2026-01-01") + c(0:2, 8:10)
temperature <- c(14, 15, 14, 12, 13, 13)
p <- zplot(day, temperature, type = "line", time_step = 1) |> zdeclare(units = "degC")
p |> zlabels(ylab = "Temperature") |>
  zaxes(x = range(day)) |>
  zribbon(lower = temperature - 1, upper = temperature + 1)
```

The band stops on 3 January and resumes on 9 January. The horizontal limits stay fixed and the vertical limits expand to include the supplied bounds. Use `zaxes(x = NULL)` to restore automatic horizontal limits. A tick or title change preserves the range rule on each axis. Supply bounds in the original units even on a logarithmic axis. If the bounds include zero or negative values, use `yscale = "symlog"` to display the full interval.

Use `zinterval()` for bounds at individual positions and `zribbon()` for supplied bounds along a continuous series. To calculate quantiles from ensemble members, choose `zensemble()`. For four equally weighted values of 1, 2, 3 and 4 the inverse empirical distribution gives a median of 2. The interpolated median from `stats::median()` is 2.5.

For series, `zfigure(a, b, share = "y")` matches just the vertical ranges. Choose `"both"` or `TRUE` to match both axes. For fields, `TRUE` combines compatible colour scales. To retain separate headings and keys, use `zlayout(a, b)`. A letter design such as `zlayout("AB", A = a, B = b)` assigns stable names to the positions. Use `ztarget(page, "B")` for the second named view. Set shared scales before nesting a figure.

For a named group palette, zplot 2.1.0.9032 also lets
you change a single group colour. If your grouped plot is called `survey`,
use `survey |> zgroups(c(South = "darkorange3"))` to recolour the southern group.

In zplot 2.1.0.9031, a line or scatter panel supplies the observations for
later marks, labels and intervals. In a figure, each selected panel supplies
its coordinates, even when the column names or number of observations differ.

```r
p <- zplot(cars, "speed", "dist", type = "scatter")
p |> zmark(pattern = "hatch", size_mm = 6)
p |> znames(labels = rownames(cars))
```

For a station survey, use `zlayer(map, stations, id = "survey", feature = "station", source_crs = 4326)` when the coordinates are longitude and latitude in WGS84. Pipe the result into `zsymbol(layer = "survey", symbol = "buoy")` to change the symbols. The station identifiers remain available. For a fault mapped with `zlayer(..., id = "fault")`, use `zline(layer = "fault", type = "fault", fault = "normal")`. The same identifier selects the trace in `zprofile(..., layers = "fault")`.

On a field, supply unlabelled point positions once with `zsymbol()`. If the field
has one set of point positions, `znames(labels = ...)` can label those
stations. Supply coordinates for a subset or when several sets are present.

| Task | Choice |
| --- | --- |
| Add georeferenced data | Use `zlayer()` for a table with `source_crs` or a spatial object. Use `zmark()` for panel coordinates. |
| Share a measurement | Confirm the same quantity with `scale = "field"`. Supply units for comparison. For independent classes pass a named colour vector as `scale`. |
| Draw a water column or terrain | Select one horizontal position with `zplot()` for a water column. Use `zprofile()` for elevation along a map route and `zsection()` for boreholes. |
| Choose a panel | `zfigure()` combines main panels. `zlayout()` preserves nested layouts. Use `ztarget()` before changing one view. `zlink()` matches present axis limits once. |
| Inspect the result | `zinspect()` describes a selection before plotting. `zdescribe()` records panel choices. Use `zsave(layout_report = "check")` with the intended file name and page dimensions. |

Within each group, drawing follows call order. Flow marks precede reference geography and spatial layers. Other marks follow spatial layers. Use `below_layers = TRUE` on a line to keep station symbols visible above the route. Labels and keys have separate placement rules. Inspect `zdescribe(map)$views[[1]]$drawing` for the order of marks and layers.

Use `zdeclare(positive = "down", datum = "MSL")` for positive depths below mean sea level. The datum applies to profiles and soundings. In a profile the horizontal axis shows kilometres and the intersection table reports metres. Give an independent survey its own vertical reference and use `zsheet(..., independent = TRUE)` to distinguish the profile from a sample of the map.

On a geological map, one layer can represent all the rock units. Give each feature a stable identifier and use the unit names for the colour key.

```r
# Template. Supply a metric terrain map, polygons in `regions`, colours named by unit and a route.
map <- zlayer(map, regions, id = "rocks", feature = "code",
              fill_by = "unit", scale = colours)
map <- zlayer(map, id = "rocks", width_mm = 0.2)
section <- zprofile(map, route_line, layers = "rocks")
section$intersections
```

## Find a plotting task

| Search term | How to express the task in zplot |
| --- | --- |
| Slice, subset, nearest neighbour | Use `at` for a coordinate, `index` for a position and `znear` for a tolerated distance. |
| Facets, small multiples, subplots | Repeat one selection with a sequence in `at` or `index`, as in `at = list(time = dates)` for three or more dates or `at = list(time = list(day1, day2))`. Use `locations` for paired station coordinates. For a table, use `group` with `layout = "panels"`. |
| Overlay, groups, series | Compare groups with `group` and identify the lines or symbols in a legend with `zgroups()`. |
| Scatter plot, points, line graph | Supply two numeric vectors or two quoted column names. Use `type = "line"` for a path in observation order. |
| Axis title, tick labels | In `zlabels()`, `xlab` describes the horizontal coordinate. In `zaxes()`, `xticks` locates ticks and `xlabels` gives their text. |
| Colour scale, colour bar, colorbar | A colour bar relates colour to a measured value. Name the quantity with `zlabels(label = )`, state the units with `zdeclare(units = )` and set the range with `limits` in `zplot()`. |
| Multi-panel figure, mosaic | Use `zfigure()` for a regular grid or `zlayout()` to retain nested arrangements. |
| Save, export, print, label overlap | Use `zproof()` to see a figure on the page and `zsave()` with `format = zformat()` for export. Request `layout_report = "check"` to test the print size or `TRUE` to save the figure with a report. |

## Publication widths

Choose where the figure will appear. The **format** sets the dimensions of the page or slide and the space available for the figure. The **style** determines the appearance of the axes, grid and data. **Output settings** let you change the typography, colour mode or stroke weight for a particular use.

```r
old <- options(zplot.format = zformat("A4", columns = 2),
               zplot.style = "Navy")
p <- zplot(1:5, c(17, 18, 19, 21, 20), type = "line") |>
  zlabels(xlab = "Day", ylab = "Temperature (°C)")
zproof(p, caption = "Figure 1. Simulated daily temperature.")
zsave(p, "temperature.pdf")
zsave(p, "temperature-slide.png", format = zformat("slide"))
options(old)
```

With 17 mm margins and a 6 mm gutter, one column measures 85 mm on A4 or 87.95 mm on Letter paper. Across both columns the available widths are 176 and 181.9 mm respectively. The wider plot gives the data more room. The lettering stays at 10.5 pt for a single panel at either A4 width.

| Intended placement | Format |
| --- | --- |
| One A4 column | `zformat("A4")` |
| Both A4 columns | `zformat("A4", span = 2)` |
| Half the usable height of a Letter page | `zformat("Letter", columns = 1, height = "half")` |
| Widescreen slide below a heading | `zformat("slide", aspect = "16:9", width = "full")` |
| Half the width of a slide | `zformat("slide", width = "half")` |
| One column of a three-column poster | `zformat("A0", columns = 3)` |
| Exact publisher dimensions | `zformat(width = 89, height = 65, units = "mm")` |

Print a format to check the dimensions. Use `zsave(zproof(p, zformat("A4")), "page.pdf")` to inspect a complete sheet at print size. The on-screen proof fits the window. Grey lines represent the surrounding text, and a sample paragraph lets you compare the type sizes. A slide or poster reserves space for a heading. The `title` argument of `zproof()` sets the heading.

A format supplied to `zsave()` overrides the project format. Explicit export dimensions in mm take precedence on each axis. With no format setting, `zsave()` retains the earlier 180 × 120 mm default and `zproof()` uses one A4 column. Raster resolution changes the number of pixels at the chosen size.

### Compare panel arrangements

The two station records below share an axis title. Matching scales allow the upper panel to omit the repeated day labels. Try changing `span` to 2 to see the effect of a full page width.

```r
temperature <- cbind(Bay = c(17, 18, 19, 21, 20), Cape = c(16, 17, 18, 19, 21))
dimnames(temperature) <- list(day = 1:5, site = c("Bay", "Cape"))
p <- zplot(temperature, at = list(site = list("Bay", "Cape")),
           ncol = 1) |> zlabels(ylab = "Temperature (°C)") |> zreference(20)
zsave(p, "stations.png", format = zformat("A4", span = 1), dpi = 300)
```

To compare arrangements at a given size, use `ncol = "auto"`. Check the selected row of `arrangements` to see how many panels fit across the page. The calculation uses the destination fonts and the space left for the data after placing headings, axes and guides.

```r
records <- zplot(temperature, at = list(site = list("Bay", "Cape")),
                 ncol = "auto") |> zlabels(ylab = "Temperature (°C)")
proof <- zsave(records, "records.png", width_mm = 176, height_mm = 85,
               layout_report = "check")
proof$arrangements
```

Before comparing panel sizes, zplot counts overlaps between tick labels and reductions in the type size of headings, axis titles and colour scale titles. Check `proof$issues` for the extra space needed in millimetres. If a grid of maps leaves unused height, try the selected row’s `try_height_mm` and check the shorter proof. Check annotation placement in `proof$labels` after the grid has been selected. A numeric `ncol` fixes the arrangement across sizes and file formats. Use the same number for PDF and SVG when small differences in font metrics could change the chosen grid. With two panel dimensions, omit `ncol` to preserve the rows and columns of the comparison.

For ordinary Cartesian plots, type size varies with panel width. Ordinary points respond to local crowding and the number of visible observations. Measured symbol sizes and explicit choices keep their assigned values. The default gap of 1.8 mm in regular grids excludes space for axes, legends and alignment. Use `options(zplot.adaptive = FALSE)` for fixed defaults. Maps and mixed layouts have separate spacing rules.

For crowded ordinations, save with `label_report = TRUE` to locate omitted names. Try a wider page or prepare an enlarged view of the affected scores. Check the exported figure at publication size.

## Compare sites at several depths

Which site warms first at each depth? In the simulated records below, `group` identifies the sites and a list of two depths in `at` selects the panels. Both panels use the same axes and one legend. The dimensions can appear in any order as long as the coordinates match the array.

```r
coords <- list(day = 1:6, site = c("Bay", "Cape"), depth = c(5, 55))
temp <- array(c(17, 18, 20, 21, 20, 19, 16, 16, 17, 19, 21, 20,
                15, 15, 15, 16, 17, 17, 15, 15, 16, 17, 17, 16),
              dim = lengths(coords))
fig <- zplot(temp, coords = coords, group = "site",
             at = list(depth = list(5, 55)), ncol = "auto",
             titles = c("5 m", "55 m")) |> zlabels(ylab = "Temperature (°C)")
fig
proof <- zsave(fig, "depths.pdf", 176, 91, layout_report = "check")
proof$guides
```

Use `share = "auto"` to keep each panel’s range and collect matching guides. For maps, a shared colour bar requires the same quantity, units, colour limits and colour rules. To combine compatible field ranges deliberately, use `share = TRUE`. The [NetCDF and Zarr example](gallery/depth-records.html) compares monthly records at two depths and maps temperature in January and July.

A table has one row per observation, so its categories come from a column. Name the column in `group` and add `layout = "panels"` for one panel per category. Two column names give panels by the first column and coloured series by the second, with one legend.

```r
zplot(CO2, "conc", "uptake", group = c("Type", "Treatment"), layout = "panels")
```

Without `layout`, one column in `group` draws every category on one set of axes. Use `rows` and `columns` to compare two categories. A missing combination has an empty panel labelled “No observations”.

```r
zplot(CO2, "conc", "uptake", layout = list(rows = "Type", columns = "Treatment"))
```

When you combine panels with `zfigure(..., share = "auto")`, zplot checks colour bars and group legends separately within each grid. If a panel differs, the guides of that type stay separate. Look in `proof$guides$reason` for the first difference. Recheck the figure after changing a scale or editing a symbol.

## Choose a height at export

A fixed map scale can leave space above and below a row of maps. At a given width, `height = "auto"` first tests the normal height. Where a shorter page could preserve the plotting area, zplot measures a second proof on the same device. The report includes rejected options. A numeric height fixes the page size.

```r
maps <- zplot(volcano, aspect = "equal") |> zdeclare(units = "m") |> zlabels(label = "Elevation")
pair <- zfigure(maps, maps, nrow = 1, share = "auto")
proof <- zsave(pair, "elevation.pdf", width_mm = 85, height_mm = "auto",
               layout_report = "check")
proof$heights
```

Use `ncol = "auto"` for a free grid, or specify either the number of columns or the number of occupied rows. The last row can be incomplete. Each trial uses the destination fonts. If two panels in a narrow row leave too little space for coordinate labels, check the same figure at two columns on the page. A shorter export cannot increase the horizontal space for labels.

## Check crowded ordinations

Call `zenlarge(p)` for a labelled ordination. Each row of `candidates` gives an extent in score coordinates and the number of names recovered, lost or still missing. The index lists all named scores, including observations outside the overview. A site and a species must have distinct labels. The comparison uses an overview at half the requested height and a pair at the full height.

```r
set.seed(16)
scores <- cbind(Axis1 = c(rnorm(18, -.5, .06), .7, .9, .5, -.8),
                Axis2 = c(rnorm(18, .1, .06), -.7, .4, .9, -.5))
p <- zordination(scores, labels = sprintf("S%02d", 1:22))
check <- zenlarge(p, width_mm = 105, height_mm = 178)
check$candidates
```

Choose the extent in relation to the scientific question. For the simulated scores, the following limits include the cluster on the left.

```r
pair <- zenlarge(p, x = c(-.74, -.29), y = c(-.12, .32), approve = TRUE)
zsave(pair, "sites.pdf", 105, 178, layout_report = TRUE)
```

## Reuse plot settings

If you only want to change a colour or add a label, pass the setting directly to `zplot()`. When you compare several maps, you may want to keep the colours and contour levels the same. Define the settings once, then reuse the lists.

```r
elevation <- list(cmap = "forest", limits = c(90, 200))
contour_lines <- list(
  contours = seq(100, 180, 10),
  index_contours = 140
)

zplot(volcano, scales = elevation, appearance = contour_lines) |> zlabels(label = "Elevation (m)")
```

Supply a named list for each group. The help for `zplot()` describes each setting.

| To change | Use | Settings include |
| --- | --- | --- |
| Fonts, line weights, gridlines and contours | `appearance = list(...)` | `style`, `family`, `strokes`, `grid`, `contours`, `contour_labels` |
| Colours for measured values and symbol sizes | `scales = list(...)` | `cmap`, `limits`, `colour_by`, `size_by` |
| Selection names and reference lines | `annotations = list(...)` | `titles`, `reference` |
| Panel arrangement and shared axes | `layout = list(...)` | `mode`, `ncol`, `share`, `locator`, `aspect` |
| Grid resolution and selection tolerance | `sampling = list(...)` | `sample`, `summary`, `interpolate`, `tolerance` |

Give each setting once. If you supply `limits` directly and in `scales`, the call stops so that you can choose which limits to use. Omitted settings keep their usual defaults. You can reuse an appearance with different scales or apply the same annotations to several records.

## Drawing styles

A closed frame helps when comparing positions on opposite edges. On a profile, use horizontal guides to estimate depth. A dense field needs enough contrast to see gradients through the grid. Keep the grid faint, then compare the result with a copy without grid lines. Use `zoutput(colour = "accessible")` to distinguish automatic series by colour and by symbol or line pattern. For a print check use `colour = "monochrome"`. Review explicit colours and continuous fields separately.

Navy is the default. Run `zstyles()` to list the twelve designs. To use Crimson throughout a project, put `options(zplot.style = "Crimson")` in the project’s `.Rprofile` or at the start of the analysis script. Each new panel stores the chosen design, so a later change to the option leaves existing figures unchanged.

```r
old <- options(zplot.style = "Crimson")
p <- zplot(lynx, type = "line")
q <- zplot(lynx, type = "line", style = "Graphite")
options(old)

fig <- zfigure(p, q, ncol = 2)
zstyle(fig, "Navy", panel = 2)
```

Navy, Crimson and Graphite draw a single data line in black. The axes, ticks and scatter points retain the style colour. Grouped series use additional colours to distinguish the groups. You can specify a different font, colour or stroke width, and keep the colour scale chosen for a map or section.

## Output settings

Choose the viewing conditions with `zformat()`. The destination sets the default lettering, spacing and line weights. Slides and posters use fewer automatic ticks per unit length. Each panel retains any explicit tick positions and symbol sizes that represent measurements.

| Destination | Compact type | Standard type | Large type | Default data line | Panel gap |
| --- | --- | --- | --- | --- | --- |
| Paper or exact dimensions | 8 pt | 8 to 10.5 pt | 13 pt | 0.40 mm | 1.8 mm |
| Slide | 16 pt | 20 pt | 25 pt | 0.60 mm | 4 mm |
| A0, A1 or A2 poster | 20 pt | 25 pt | 31 pt | 0.60 mm | 6 mm |

Tick labels use 90% of the base size. To prepare a smaller greyscale version for a particular publication, use `zoutput()`. A later colour export uses the original colours.

```r
p <- zplot(cars, "speed", "dist")
print_copy <- zoutput(typography = "compact", colour = "monochrome")
zsave(p, "print.pdf", format = zformat("A4"), output = print_copy)
zsave(p, "colour.pdf", format = zformat("A4"))
```

Set `options(zplot.output = print_copy)` to reuse the settings throughout a project. Use `output = NULL` for the destination defaults. Explicit type sizes and stroke widths take precedence. For a group comparison, check whether the lines remain distinguishable in greyscale. The layout report includes the base size (`font_pt`), tick label size (`tick_pt`) and data line width (`line_mm`) for each panel.

## Stroke weights for figures and maps

Data lines, axes, ticks and grid lines have separate widths in millimetres. Light, standard and heavy data lines measure 0.30, 0.40 and 0.60 mm respectively. A standard Navy line plot uses 0.24 mm for the frame, 0.21 mm for ticks and 0.14 mm for dashed major grid lines.

Arrowheads grow with the shaft width and their points end at the supplied coordinates. A dashed arrow has a solid head. Straight arrow tails use the selected line cap. On a curved map route, zplot measures the head length on the page after projection. Streamline direction markers sit halfway along the longest connected part of each drawn path, measured in millimetres.

![Light, standard and heavy strokes applied to the same lynx series and map of southern Africa](img/stroke-profiles.png)

### Fonts and tick marks

Navy, Crimson and Graphite use sans serif lettering. On paper, ticks extend 1.15 mm inwards on all four sides and 1.15 mm outwards on the bottom and left. Each length matches the ticks in Corners. For serif lettering and purely inward ticks on all four sides, add the following settings to your `.Rprofile` after installing **zplot**. New panels store both choices for later sessions.

```r
options(
  zplot.family = "serif",
  zplot.strokes = zplot::zstrokes(tick_direction = "in", mirror_ticks = TRUE)
)
```

Use `tick_direction = "out"` for outward ticks. With `mirror_ticks = TRUE`, the opposite edges repeat the ticks. Labels stay outside the frame. The direction setting applies to Cartesian axes, including secondary axes. Map borders and colour bars have separate settings.

![Trunk circumference against age for three orange trees, with outward ticks and sans serif lettering on the left and inward ticks and serif lettering on the right](img/type-ticks.png)

To show a symbol at each observation and in the legend, use `zgroups(..., symbols = c(5, 0, 8), markers = TRUE)`. The [R script for the orange trees](gallery/type-ticks.html) uses the Orange data supplied with R.

You can choose a different font or tick direction for a single figure. Use `zstyle(fig, panel = 2, family = "serif")` to change the second panel of a figure.

```r
p <- zplot(1:6, c(2, 4, 3, 5, 4, 6))
zfigure(p, family = "sans",
        strokes = zstrokes("light", line = "standard", tick_direction = "out"))
```

Choose `"light"`, `"standard"` or `"heavy"` for a whole figure or for a particular role. You can also set an exact width in millimetres. For an individual arrow, `zmark(..., width_mm = 0.4, size_mm = 3)` sets the shaft width and head length. The [gallery script](gallery/stroke-profiles.html) reproduces the profile comparison.

### Direction along a path

Use `arrow_at` when both endpoints have a meaning, such as the first and last positions of a tagged fish. The arrowheads follow the line at fractions of its length on the page. Uneven sampling does not change the spacing along a given path. If a gap divides the line, zplot uses the longest connected section.

```r
p <- zplot(volcano, strokes = zstrokes(head = "curved"))
zmark(p, c(8, 16, 22, 48), c(12, 42, 56, 69), "line",
      arrow_at = c(.25, .75), colour = "white")
```

For a label along a path, add `text = "Survey line"` to the line mark. Letters run from left to right or from bottom to top on a vertical path. With `just = c("left", "bottom")` the text starts at the left end of the longest visible stretch, above the line. Use `offset_mm = c(3, 1)` to move 3 mm along the line and 1 mm to the left of the direction of the text. Use `linetype = 0` to draw only the lettering.

For a dissolved oxygen transect, use `text = zlabel("O_2", "mg L^-1")`. A plotmath expression can include a fraction such as `expression("Velocity" ~ frac(Q, A))`. The letters turn along the path, while the numerator and denominator turn together. Choose one colour and face for the expression. Check `proof$labels` for labels omitted on short paths.

![Four arrowhead shapes at the ends of straight lines and along curves, with light, standard and heavy strokes](img/arrow-shapes.png)

Choose `"open"` for straight wings or `"curved"` for flared wings. The filled shapes are `"stealth"` and `"triangle"`. Set `head` in `zstrokes()` for the whole panel or in `zmark()` for one path. The [arrowhead comparison](gallery/arrow-shapes.html) uses the same paths at each weight.

### Join symbols with straight and curved paths

Give a point and a connector the same coordinates. The ends of planar segments and arrows now follow the outlines of circles, squares, diamonds and triangles drawn with `zmark()`. You can add the points before or after the connectors. A transparent symbol keeps its centre clear.

```r
p <- zplot(volcano, cmap = "forest")
p |>
    zmark(c(10, 45), c(25, 65), pch = c(21, 23), size_mm = 6,
          fill = NA, colour = "white") |>
    zmark(10, 25, "arrows", 45, 65, bend = 35, colour = "white")
```

![Straight and curved paths joining transparent circles, squares, diamonds and triangles](img/bezier-links.png)

`bend` sets the departure angle in degrees. Positive angles turn to the left looking from the start towards the end. For an asymmetric curve, supply two control points in the same coordinates as the endpoints, e.g. `control = rbind(c(18, 50), c(35, 20))`. The arrowhead follows the tangent where the curve reaches the symbol. The [Bézier example](gallery/bezier-links.html) compares both methods.

On maps these are schematic paths. Use `path = "geodesic"` for a route along the ellipsoid. To set manual clearances, `shorten_mm = c(2, 3)` starts the line 2 mm from the first position and stops 3 mm before the second. Use `shorten_mm = 0` to connect the centres. A continuous data series still passes through its observations.

![Acoustic telemetry schematic with a wave between the fish tag and hydrophone, a coiled lead and direction marks along the radio link and fish track](img/connections.png)

The [acoustic telemetry script](gallery/connections.html) uses `decoration = "wave"` for the acoustic signal and `decoration = "coil"` for the cable. Both are schematic symbols. Use plain lines for measured values. The options `amplitude_mm` and `pitch_mm` control the height of each oscillation above the centreline and the distance between successive peaks.

### Scientific labels and units

Use `zlabel()` to keep words and unit symbols upright while setting subscripts and powers. In the [oxygen example](gallery/math-labels.html), both panels show the same simulated daily cycle. The arrow marks the minimum, and the expression at the lower right gives the daily range.

```r
zplot(1:5, c(8, 7, 6, 5, 4)) |>
  zlabels(xlab = zlabel("Time", "h"), ylab = zlabel("Dissolved O_2", "mg L^-1"))
```

![The same simulated oxygen concentration over a day with serif and sans serif labels](img/math-labels.png)

For a Greek letter or a fraction, use an R mathematical expression, e.g. `zlabel(expression(Delta*T), "degC")`. Axis titles and colour scale labels use the dimensions of the expression on the output device. The units in a label affect only the displayed text. Use `zdeclare()` for the measurement metadata.

## LaTeX maths, patterned fills and symbol outlines

### Write equations in labels

The [tidal example](gallery/latex-maths.html) shows two simulated tides with a phase difference of one sixth of a cycle. Use `ztex()` to place an equation in the title, give each station a legend label and mark the phase difference on the graph. Each fraction on the horizontal axis has a separate tick position.

![Simulated tidal elevations at the mouth of an estuary and in a lagoon, with phase in radians](img/latex-maths.png)

```r
install.packages("latex2exp")  # Once, for LaTeX notation
phase <- seq(0, 2*pi, length.out = 121)
zplot(phase, sin(phase)) |> zlabels(title = ztex(r"(Elevation $\eta$ (m))")) |>
    zaxes(xticks = (0:2)*pi, xlabels = ztex(c("0", r"($\pi$)", r"($2\pi$)"))) |>
    zmark(pi/2, .6, "text", text = ztex(r"($\theta = \frac{\pi}{2}$)"), size = 10)
```

Enclose maths in dollar signs. R raw strings preserve each backslash. The optional **latex2exp** package converts common LaTeX commands to R mathematical expressions, which zplot measures on the output device. No TeX installation is required. For a list of supported commands, run `latex2exp::latex2exp_supported()`. You can still supply R expressions directly.

### Distinguish groups in a monochrome figure

The [kelp example](gallery/texture-fills.html) uses one pattern per sampling depth. The legend repeats the texture and shape of each symbol. The same textures distinguish the groups in bars and box plots.

![Simulated kelp blade lengths at three depths, with the range and median, mean and box plot for each depth](img/texture-fills.png)

```r
patterns <- list("hatch", ztexture("dots", spacing_mm = 1.25, size_mm = .44), "cross")
zdistribution(iris$Sepal.Length, "box", iris$Species,
              colour = "#183C46", pattern = patterns)
```

Choose `double` for paired lines, `dash` for staggered strokes or `plus` for separate plus signs. Use `ztexture("hatch", angle = -45)` or `ztexture("double", angle = -45)` to flip the default diagonals horizontally. The `brick` and `triangle` patterns repeat across larger areas. For firebrick hatching inside a navy outline on an ivory background, use `zmark(pattern = ztexture("hatch", colour = "firebrick"), colour = "navy", fill = "ivory")`. To reuse an appearance on a map, save a line texture with `ztexture()` and pass the same object as `pattern` to `zhatch()`. [Compare the patterns in filled areas and 6 mm points](img/hatch-styles.png).

Give the patterns in factor order for distributions and in colour order for `zgroups()`. For a single point, rectangle or polygon, use `zmark(..., pattern = "hatch")`. Set the angle in degrees and the spacing in millimetres. A larger bar then contains more lines at the same spacing.

### Join lines to symbol outlines

A symbol at every observation can obscure a densely sampled curve. The [temperature example](gallery/marker-joins.html) uses simulated observations at 15-minute intervals. Both curves follow every observation, with a symbol every three hours. The grid remains visible through the transparent centres.

![Two simulated temperature records with the lines drawn through the symbols on the left and up to the outlines on the right](img/marker-joins.png)

```r
hour <- seq(0, 24, by = .25)
temp <- 18 + 1.5 * cos(2*pi*(hour - 15)/24)
zplot(hour, temp, type = "line", group = rep("Surface", length(hour))) |>
  zlabels(xlab = "Hour of day", ylab = zlabel("Temperature", "degC")) |>
    zgroups(c(Surface = "#006963"), markers = TRUE, marker_every = 12,
            symbols = 21, fill = NA, size_mm = 4.7, marker_gap_mm = 0)
```

Use `marker_gap_mm = 0` to join the line to the outline of a closed symbol. A positive value leaves a gap in millimetres along the curve. The [85 mm version](img/marker-joins-85.png) uses a gap of 0.35 mm. To apply outline joins to new panels, set `options(zplot.strokes = zplot::zstrokes(marker_gap = 0))` in your `.Rprofile`. Use `marker_gap_mm = "through"` for a panel with lines through the centres.

## Describe the views and their sources

Use `zdescribe()` to check the selected coordinates, units and reference system of each panel. For earlier scripts see [updating development scripts](#updating-development-scripts).

```r
library(zplot)
lat <- seq(-40, -20, 2)
lon <- seq(5, 25, 2)
day <- 1:30
warming <- function(i, j, k) 28 - abs(lat[i]) / 3 + lon[j] / 10 + sin(k / 5)
sst <- array(0, c(11, 11, 30), list(lat = lat, lon = lon, day = day))
sst[] <- warming(slice.index(sst, 1), slice.index(sst, 2), slice.index(sst, 3))
map <- zplot(sst, at = list(day = 10)) |> zdeclare(units = "degC") |>
  zlabels(label = "Temperature (°C)", title = "Day 10")
record <- zplot(sst, at = list(lat = -30, lon = 15)) |>
  zlabels(xlab = "Day", ylab = "Temperature (°C)", title = "30°S, 15°E")
fig <- zfigure(map, record, ncol = 2)
zdescribe(fig)
```

The printed table has one line per view. The first view is a map, because its axes are latitude and longitude, and the second is a plot. Where zplot has no evidence for a fact, the description contains the word unknown. Supply the missing information with `zdeclare()`, for example `zdeclare(p, crs = "EPSG:32734")` for a grid in metres.

### Draw isolines of a second field

Height contours over temperature are a familiar sight on weather charts. Give `zisolines()` the panel and a second field. The two fields can have different grids, and each keeps its units and levels. With a separate colour for each level, the key pairs each requested value with its line sample. Check the layout report for levels outside the field range and curves too short for direct labels.

```r
height <- outer(lat, lon, function(a, b) 1450 + 3 * a + 25 * sin(b / 6))
height <- zplot(height, coords = list(lat = lat, lon = lon)) |> zdeclare(units = "m") |>
  zlabels(label = "Height")
chart <- zisolines(map, height, levels = seq(1320, 1420, 20))
```

Isolines join places with equal values of a continuous quantity. Habitat classes have no intermediate values, so zplot refuses to contour the codes.

### Average before plotting

Use `reduce` to combine days, depths or ensemble members. Here the first ten days become one mean map. The result records how many days contributed to each cell.

```r
early <- zplot(sst, at = list(day = c(1, 10)), reduce = list(day = "mean")) |> zdeclare(units = "degC") |>
  zlabels(label = "Mean temperature (°C)", title = "Days 1 to 10")
```

Months differ in length. When the time axis has recorded bounds, `reduce = list(time = list("mean", weights = "bounds"))` weights each month by its number of days.

### Edit and letter the panels you choose

Each view has a path. In a mosaic, `"1/2"` is the second panel of the first group. `ztarget()` directs later edits to the views you name, and `ztags()` letters the main results in page order. A locator map or a marginal histogram supports another view and receives no letter.

```r
page <- zlayout(fig, zjoint(cars$speed, cars$dist, xlab = "Speed", ylab = "Distance"),
                ncol = 1)
page <- zreference(ztarget(page, "1/2"), 20, linetype = 2)
page <- ztags(ztarget(page, NULL))
```

### Compare fields in different units

Two maps can share a colour bar only when the quantity and the units agree. Convert one of the fields first. zplot changes the units in the title and records the conversion in the description of the panel.

```r
kelvin <- zplot(sst[, , 20] + 273.15, coords = list(lat = lat, lon = lon)) |> zdeclare(units = "K") |>
  zlabels(label = "Temperature (K)", title = "Day 20")
day20 <- zconvert(kelvin, "degC", function(k) k - 273.15)
both <- zfigure(map, day20, ncol = 2, share = TRUE)
```

### Ordinations and trees

Pass the fitted object to `zordination()`. The axis titles then state each percentage and the total on which the percentage is based. For non-metric scaling the first axis title gives the stress. The method has no variance per axis, so percentages are refused.

A clustering and a phylogeny both look like trees, but the axes differ. The joins of a clustering lie at the dissimilarity where two groups merge. Branches of a phylogram have lengths in units that you state, for example substitutions per site.

```r
flowers <- zordination(prcomp(iris[1:4], scale. = TRUE), iris$Species,
                       variables = TRUE, title = "Iris flowers")
cars8 <- ztree(hclust(dist(scale(mtcars[1:8, 1:4]))), title = "Eight cars")
abc <- list(edge = rbind(c(4, 5), c(4, 3), c(5, 1), c(5, 2)),
            tip.label = c("Species A", "Species B", "Species C"),
            edge.length = c(1, 3, 2, 1.5))
phylogeny <- ztree(abc, units = "% sequence divergence", title = "Phylogram")
ztags(zlayout(chart, flowers, cars8, phylogeny))
```

In scaling 1, the distances between sites approximate the distances in the analysis. Choose `scaling = 2` when the correlations between variables are the subject. The arrows share one multiplier, which you can find with `zdescribe()` and report in the caption. To place the trees beside a reordered matrix, use `zcluster(x, margins = TRUE)`.

### Inspect one panel of a figure

Select a cell in one map and see the result in the full figure. Choose the field with `ztarget()` and start a session. The marked position appears in that map. When you supply the series, the record for the selected cell appears below the figure.

```r
session <- zexplore(ztarget(both, "1"), series = sst, time = day)
session <- zaction(session, "select", x = 15, y = -30)
session$inspection$value
zviews(session)
```

## Statistical and spatial examples

See the [design notes](design.html) for a comparison with other plotting packages.

### Distributions, relationships and grouped records

![Iris petal lengths by species, a linear fit, central intervals and mean sepal width by petal dimensions](img/distributions.png)

```r
a <- zdistribution(iris$Petal.Length, "empirical", group = iris$Species, rug = TRUE)
b <- zfit(iris$Petal.Length, iris$Petal.Width, interval = "prediction")
c <- zdistribution(iris$Petal.Length, "halfeye")
zsave(zlayout(c("AA", "BC"), A = a, B = b, C = c),
      "iris.pdf", width_mm = 180, height_mm = 155)
```

Each empirical curve ends at one. If you also want to show how much each group contributes to the total weight, use `pooled = TRUE`. The fitted line is an ordinary least squares regression. Choose `"confidence"` to show the uncertainty in the estimated mean, or `"prediction"` to show where a single new observation may fall if the assumptions of the model are correct.

To keep group colours consistent when a subset omits a station, use a factor with the full set of station levels or supply a named colour for each station. Character labels sort alphabetically, so `St10` precedes `St2`. A grouped histogram uses the same breaks for all groups. Inspect `p$summary$count` for the total weight in each interval and group.

Missing values affect these figures in different ways. `zjoint()` uses only complete pairs, so the marginal histograms and the scatter plot have the same observations. `zpairs()` selects the complete pairs separately for each scatter plot. `zplot()` with `group` and `layout = "panels"` keeps a panel for a factor level that has no observations. Use `zreduce()` when you want the number of observations as well as the mean or sum in each bin. `zcluster()` reorders a matrix and keeps the original row and column numbers.

### Compare a sequence of fields

![Simulated rainfall with a fixed scale. Stippling marks daily totals above 60 mm.](img/rain.png)

To make an animation, we write a function that returns one frame. The function can read a single date from a NetCDF file or a delayed **rzarr** variable, so the entire dataset does not have to be in memory. **zplot** first goes through all the frames to check the grid and find a common colour range. Do not change the data file until the export is complete. If a day is missing, return a field of missing values on the same grid.

```r
file <- rzarr::zarr_example_netcdf("profiles")
month <- function(i) {
    zplot(file, variable = "temperature", index = list(depth = 1, time = i), cmap = "thermal") |>
      zlabels(label = "Temperature (K)")
}
dates <- vapply(1:12, function(i) as.character(month(i)$selection$time), character(1))
movie <- zmovie(month, dates, title = "NOAA GODAS")
zstill(movie, 3)
zanimate(movie, "godas.png", fps = 3)
```

You need **ragg** and **digest** to save an animated PNG. If a viewer does not support animation, it shows the first frame. The colour limits and the grid are fixed by default. Set `rescale = TRUE` in `zmovie()` if you want the limits to change, or `moving = TRUE` if the grid moves, and the figure will state your choice. For a nonlinear colour scale, apply `zscale(method = "log")` to each panel before you make the movie. A logarithmic scale needs positive observations and limits. Interpolation always uses the original units.

### Surfaces, volumes and landscapes

The companion package **zplot3d** draws surfaces, volumes, shaded landscapes, faults and flow paths. Load the package with `library(zplot3d)`, which also loads **zplot**. A 3D view keeps the source coordinates, units and vertical direction, and `zfigure()`, `zplate()`, `zsave()` and `zdescribe()` treat the view as another panel. Pair each view with a map or section from **zplot**, because perspective and lighting make distances and colours harder to compare.

Sections and slabs need only **zplot**.

### Follow a current through a volume

Select a time before loading the field. With a NetCDF file or a local Zarr store, use
`zslab(path, "thetao", index = list(time = 9))` for a variable with dimensions
`x`, `y`, `z` and `time`. Use `axes` to specify other names. For a named R array,
omit the variable name. The returned order is y, x, z.

With the development source, inspect `attr(v, "zplot_grid")` on a slab named `v`. A slab retains its coordinates. `zslice()` converts positive-down depths to negative heights, as does `zmedium()` in **zplot3d**. Give raw arrays increasing heights or name the depth dimension when using `zslab()`. Index axes describe positions in an array. Physical unit labels and inclined sections require coordinates. Use projected metres for terrain. A distance measured in projected grid kilometres can differ from the geodesic distance.

Use `ztransect()` to retain individual casts, their spacing and bottom depths. Use `zslice()` for a regularly sampled cut through a volume, `zprofile()` for a terrain surface and `zsection()` for boreholes. The same x and y table can define each route on the same projected grid. Check the direction before interpreting offsets or dip.

```r
file <- rzarr::zarr_example_netcdf("profiles")
map <- zplot(file, variable = "temperature", index = list(time = 1, depth = 1))
stations <- data.frame(station = c("A", "B", "C"), x = c(12.5, 13.5, 14.5),
                       y = c(-34, -33, -32))
v <- zslab(file, "temperature", index = list(time = 1), axes = c("lon", "lat", "depth"))
cut <- zslice(v, stations, limits = c(285, 293))
cut <- cut |> zreference(-100) |> zmark(100, -75, colour = "white")
zdescribe(cut)$views[[1]]$scale_counts
plate <- zplate(Map = zmark(map, cut, type = "line"), Section = cut, title = "January")
report <- zsave(plate, "section.png", format = zformat(span = 2), layout_report = TRUE)
report[c("status", "unchecked", "placement", "scales", "issues")]
```

Triangles identify clipped ends of a continuous colour bar. The counts refer to finite samples on the field grid, before interpolation to device pixels. Interpolated samples along a section cannot estimate a fraction of ocean volume. The placement report separates the fraction of a sheet occupied by the figure from the fraction of the figure occupied by panel frames. For a scene, `report$scales` counts values from every part drawn with the shared scale. A vertex used by several triangles may contribute several times. The scene report records the image frame and the positions of axis labels, ticks and slice labels. A checked layout can still have omissions in `report$issues`. Inspect custom drawings and the spacing between labels and data at publication size. Compare the surface and vertical sections in the [Agulhas ring example](gallery/agulhas-ring.html).

The
[Agulhas example](https://ajsmit.github.io/zplot-pages/gallery/agulhas-ring.html)
uses one temperature field for the 12 °C surface and its section. The section
moves with the ring. The camera and colour limits remain fixed.

For coverage and spread, pass `zspread()` a function
that loads one member at a time and inspect the count alongside the standard
deviation. Variation between dates and disagreement between models describe
different sources of variation.

### Compare distances on a projected map

![Geodesic across the Pacific and 850 km circles at five latitudes](img/routes.png)

```r
zbasemap() |>
    zcircle(179, 65, radius = 850) |>
    zroute(c(144, -122), c(36, 48), colour = "#BA4820", width_mm = .6)
```

`zroute()` needs the **geosphere** package. It joins consecutive positions along the shortest path on the WGS84 ellipsoid. The circles in the [gallery](gallery/routes.html) all have the same radius on the ground, and their different shapes on the page show the effect of the projection.

## Inspect a cell and follow a transect

![A simulated temperature field with linked time series, depth profile and transect](img/explorer.png)

To explore a large photograph, pass the path of a local 8-bit RGB or RGBA file to `zstudio()`. Drag a rectangle to enlarge a region. Click to retrieve the original pixel and its position. The displayed preview can be coarser than the selected pixel. A tiled GeoTIFF with lower-resolution overviews reduces the amount of data needed to draw each view.

`zstudio()` opens a map that you can explore. Click on a cell, and its time series and depth profile appear beneath the map. You can also use the arrow keys to move to a neighbouring cell. To see the values along a transect, choose **Add transect vertex** and click along the route.

The [working example](gallery/explorer.html) uses simulated temperatures. Install **sf** and **Shiny**, run `source("code/explorer.R")` in your copy of the website repository, and then run `print(zstudio(session))`. You can also make the same selections in a script, for which you do not need **Shiny**.

```r
library(zplot)
cube <- array(1:240, c(4, 6, 10))
field <- zplot(cube[, , 1]) |> zlabels(label = "Abundance")
s <- zexplore(field, series = cube, time = 2001:2010,
              source = "Simulated counts")
s <- zaction(s, "vertex", x = 1, y = 2)
s <- zaction(s, "vertex", x = 5, y = 3)
s$inspection
zsave(zviews(s), "section.pdf", width_mm = 190, height_mm = 145)
```

To summarise an area, choose **Select region** and click on two opposite corners. The charts then show the mean of all the cells with centres inside the rectangle. If the cells differ in size, supply a matrix of cell areas as `weights` in `zexplore()` to calculate area-weighted means. Each mean is calculated from the measurements that are available at that time or depth.

```r
region <- zaction(s, "brush", x = c(2, 4), y = c(1, 3))
region$region$series  # Mean, contributing cells and total weight by year
zviews(region)
```

The arrays for the time series and the depth profile must have their dimensions in the order *y*, *x*, and then time or depth, with *x* and *y* increasing. For a large NetCDF file or Zarr store, select the region before you load these arrays. The inspector reports the value of the selected cell, even when the colours on the map are interpolated. If you processed the field, you can supply the original values with `raw` and explain missing data with `reasons`. Without the original values, the inspector reports the source value as unknown.

For an example with ocean temperatures, install **rzarr**, **ncdf4**, **sf** and **ragg**, and run `source("code/linked-godas.R")`. This [GODAS example](gallery/linked-godas.html) reads the temperatures from a NetCDF file. The map and transect show January 2020 at a depth of 5 m, the time series has 12 months, and the profile has 25 depths.

Two buttons save your work. **R and data** saves the arrays, the sources, the projection and your edits together with an R script. Extract the archive and run `Rscript --vanilla replay.R` in the new directory to draw the figure again. You can do this without an internet connection once **zplot** and the packages used by your map are installed. The archive contains the measurements, so make sure that you are allowed to share them with others. **Style** saves only your changes to the layers, contours and labels, and you can apply them to another map that has the same names and compatible units.

```r
# Template. Run in the directory of the extracted archive.
s <- readRDS("source.rds")  # Start from the original session in the archive.
for (cmd in readRDS("style.rds")) {
    s <- do.call(zaction, c(list(s), cmd))
}
```

## Scripts and figure extensions

Write the names of columns in quotation marks, including any spaces and units. Two columns with the same name cause an error, so rename one of them first. Inside a loop or a function, use `print()` to draw a figure, or give it to `zsave()`. Save the first plot as an R object. You can then try different settings on copies of the same observations.

```r
measurements <- data.frame(day = 1:4, "Dry mass (g)" = c(3, 5, 4, 7),
                           check.names = FALSE)
draw_measure <- function(column) {
    zplot(measurements, "day", column, type = "line")
}
for (column in "Dry mass (g)") print(draw_measure(column))
```

If none of the layouts suits your page, write your own with `zcompose(data, draw)`. Your drawing function receives the data and the resolution in dots per inch, and you place the panels in **grid** viewports with `zdraw()`. For a field, `bare = TRUE` lets you add your own drawing before the contours (`underlay`) or after the last marks (`overlay`). `zproject()` converts longitude and latitude to positions on the map.

## Climate classes and sites

![Global climate classes with populated places and ten numbered cities](img/climate.png)

Land cover and climate maps use numbers as codes for categories. `zclasses()` gives each code a fixed colour, and the key has the same order as the codes that you supply. For a regional map, you can show all the classes in the key or only those that are present. The original codes remain in the field, so you can still use them in a mask. If a code has no colour, **zplot** stops with an error.

```r
cover <- matrix(c(0, 2, 0, 4, NA, 2), 2)
zplot(cover) |> zlabels(label = "Land cover") |>
    zclasses(c(Water = "#709FBE", Grass = "#DFCE88", Forest = "#347862"),
             values = c(0, 2, 4))
```

The [global](gallery/climate.html) and [southern African](gallery/southern-africa.html) examples use the [Köppen–Geiger classification](https://doi.org/10.1038/s41597-023-02549-6) for 1991–2020, from the [Stanford data portal](https://data.naturalcapitalalliance.stanford.edu/dataset/sts-b04939b0df93eb3f4305a065933c66122a0edc6fa425b157b99aa7b4b4446d20). The world map samples the grid at intervals of 0.1°, and the regional map uses the original cells of 30 arc seconds. The red dots on the world map are [Natural Earth populated places](https://www.naturalearthdata.com/downloads/10m-cultural-vectors/). They show only where the places are, and contain no information about the number of people.

![Climate classes of southern Africa and selected cities](img/southern-africa.png)

![IUCN urban and industrial occurrence and climate classes](img/occurrence.png)

The [ecosystem example](gallery/occurrence.html) adds a second raster, which maps urban and industrial ecosystems. A block of five arc minutes is red if it has at least one such cell. All other blocks show the climate class at their centres. Remember that the source records only where the ecosystem occurs, so a block without red does not prove that it is absent. The map was adapted from [Keith et al. (2020), T7.4](https://doi.org/10.5281/zenodo.4018314) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Labelled contours

```r
zplot(volcano, contours = seq(100, 190, 5), index_contours = seq(100, 180, 20),
      contour_colour = "#60361D", cmap = c("#D2E3CF", "#FFF8DC", "#F6C78B")) |>
  zlabels(label = "Elevation (m)", xlab = "Grid column", ylab = "Grid row")
```

![Approximate elevations at Mount Eden with labelled index contours every 20 m and intermediate contours every 5 m](img/contours.png)

Index contours are heavier lines at regular intervals that make a map easier to interpret. Choose them from the levels in `contours`, and **zplot** will label them for you. You can change the two line widths with `contour_width` and `index_width`. If you prefer to label every contour and draw all the lines with the same width, omit `index_contours` and use `contour_labels = TRUE`.

You can also write your own labels. Supply a character vector in the same order as the levels, or a function such as `contour_labels = function(z) sprintf("%.1f m", z)`. An empty string leaves a level without a label. `contour_size` sets the size of the labels in points. `contour_colour` takes one colour for all the lines or one for each level.

By default, **zplot** places one straight label along each continuous contour where space permits. For longer lines, `zrelief(p, repeat_mm = 60)` repeats the labels at intervals of about 60 mm.

### Curved contour labels

Use `curved = TRUE` to turn each character along the contour. **zplot** measures the letters on the page after projection. Where a bend is too sharp, the label moves to a gentler section or is omitted. A white outline around the letters helps when the contours lie close together.

```r
p <- zplot(volcano, contours = seq(100, 190, 5),
           index_contours = seq(100, 180, 20), contour_colour = "grey30")
zrelief(p, curved = TRUE, label_colour = "black", halo = "white",
        label_face = "bold")
```

![Table Mountain and Devil’s Peak in Cape Town, with 20 m contours and heavier index contours every 100 m](img/cape-relief.png)

The [Cape Town script](gallery/cape-relief.html) uses [Mapzen Terrain Tiles](https://registry.opendata.aws/terrain-tiles/), with global terrain data courtesy of the U.S. Geological Survey. It applies a Gaussian filter with a standard deviation of 0.85 grid cells and interpolates the elevations with cubic splines. The contours and shaded relief use the same smoothed surface. North is at the top.

## Filled contours

Filled contours show ranges of values as areas of one colour. Add `bands` to draw them from a two-dimensional array or from a field that you selected in a NetCDF file or Zarr store. The breaks must have the same units as the measurements.

```r
zplot(volcano, bands = seq(100, 180, 10), cmap = "forest",
      contours = seq(100, 180, 10), index_contours = c(120, 150, 180)) |>
  zlabels(label = "Elevation (m)")
```

![Two daily temperature maps with a shared interval key and labelled index contours](img/bands.png)

In which band does a value belong if it is equal to a break? It belongs to the higher one. With `bands = c(18, 20, 24)`, the first band has values below 18 and the last has values of 24 and above. The pointed ends of the key show that these two bands have no outer limit. All the bands have the same width in the key, even if their ranges differ.

Set `cmap` and `contours` when you create a field or change both later with `hill |> zscale(cmap = "forest") |> zisolines(levels = c(120, 150, 180))`. To distinguish values outside a chosen interval, supply explicit breaks in `zbands()`, then use `zscale(under = "navy", over = "orange")` in the pipe.

With `zbands()` you can add bands to an existing field. Choose the number of bands, a fixed width, or your own breaks and colours. If you combine panels with `share = TRUE`, **zplot** calculates automatic breaks from all of them together, and keeps the classes that are empty.

```r
hill <- zplot(volcano, cmap = "forest") |> zlabels(label = "Elevation (m)")
zbands(hill, binwidth = 10)
zbands(hill, bins = 8, render = "raster")
zbands(hill, breaks = c(120, 150, 180),
       colours = c("#DDE9DC", "#A7CBA5", "#F6D595", "#AE6346"))
```

By default, explicit breaks separate intervals with open ends. For bounded intervals, use `zbands(hill, breaks = c(90, 120, 150, 200), extend = "neither", spacing = "proportional")`. The interval from 150 to 200 m then occupies 50/110 of the colour bar. An interior threshold belongs to the higher band. The last band includes the closed upper endpoint. Use `ticks = c(90, 150, 200)` to label selected boundaries or `extend = "max"` for an open upper interval. Closed ends must include all observed values.

These regular grids need the **isoband** package, which interpolates between the grid centres to find the edges of the bands. There are two consequences that you should know about. If one corner of a rectangle between four centres is missing, the entire rectangle remains empty, so gaps look wider than they do on a map of the original cells. Also, the edge of a band may be in a slightly different position from the edge of a cell. When it is important to show which cells satisfy a condition, add hatching or dots, which are calculated from the original cells. Values at the outside of the grid extend to the cell edges, and recorded breaks in time separate the bands.

![A latitude–time section and a daily map with cross-hatching below 19 °C and stippling above 24 °C](img/band-masks.png)

In PDF and SVG files the bands are polygons. Complicated fields can produce large files, and you can make them smaller by setting `render = "raster"` in `zbands()`. This option needs **ragg** and saves the bands as an image at the resolution of the export, while the lines and text remain sharp. The scripts for the [bands](gallery/bands.html) and the [band masks](gallery/band-masks.html) reproduce the two figures.

## Two views of a Zarr array

Here we draw a map and a time section from the same array. We use the sea surface temperature (SST) for November 2019 that comes with **rzarr**. In the second panel, `index = list(lon = 30)` selects the column of the grid at 11.475°E. Both panels have latitude on the *y* axis.

```r
library(rzarr)
store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")

day <- zplot(sst, at = list(time = "2019-11-15"), cmap = "thermal", contours = 20, contour_labels = TRUE) |>
  zlabels(title = "15 November")
section <- zplot(sst, x = "time", y = "lat", index = list(lon = 30), cmap = "thermal", contours = 20, contour_labels = TRUE) |>
  zlabels(title = "Along 11.475°E")
fig <- zfigure(day, section, ncol = 2, share = TRUE,
               title = "Angola–Benguela front")
fig
zsave(fig, "front.pdf", width_mm = 210, height_mm = 130)
```

![An OSTIA map and latitude–time section with a shared scale and the 20 degree Celsius isotherm](img/ocean.png)

There are two ways to select data. Use `at` when you know the coordinate and `index` when you know the position, counting from one. When you supply a range, both ends are included. A range of longitudes runs to the east, so `c(350, 10)` crosses Greenwich. If your site is not exactly on the grid, `at = list(lon = znear(11.48, 0.02))` accepts the nearest longitude within 0.02°. If two longitudes are equally near, you must choose one yourself. The data may be a path to a local Zarr directory with the name of a variable, a delayed calculation, or an **rzarr** variable that is already in memory.

## Inspect a selection before plotting

```r
sst <- rzarr::zarr_lazy(rzarr::zarr_example(example = "ostia"), "sea_surface_temperature")
zinspect(sst)
plan <- zinspect(sst, index = list(lon = 30))
plan
plan$coords$time
```

Before you draw a large dataset, find out how much data you are about to read. `zinspect()` reads the coordinates and the metadata, but not the measurements. For the [OSTIA section](gallery/time.html) it shows that the selection has 30 days and 80 latitudes at one longitude. These 2,400 values need 9,600 bytes before compression. The actual use of memory may be higher, because Zarr stores are read in chunks and delayed calculations may need additional values. If you use a preview, the estimate also includes the values that are read and then skipped.

`zinspect()` accepts the same selections as `zplot()`. Two coordinates in `at` are the limits of a range. With `at = list(time = as.list(days))`, each day is a separate selection, and the estimate adds the reads of all panels. The printed result states which of the two applies.

The result also shows the codes for missing values, the packing of the data, and the dimensions before and after the selection. If you already made a selection in **rzarr**, the original dimensions are those of the selection. Some files store measurements as unsigned integers to save space (the `_Unsigned` attribute is true). For these, supply the path and the name of the variable directly. **zplot** then removes the missing codes and converts the integers before it applies the scale and offset.

## Time gaps and display interpolation

A day with no record is different from a day whose record has missing values. If the file includes time bounds, **zplot** leaves the unsampled intervals blank and interrupts lines and contours there. If it has no bounds but you know the sampling interval, set `time_step`. Its unit is days for dates and seconds for date-times. For numeric model time it is the unit of the original time axis. You may also use a duration, such as `as.difftime(6, units = "hours")`, with date-times. If the intervals differ in length, supply the bounds yourself. With neither bounds nor a time step, a cell extends halfway to the next observation, and the gap will not be visible.

```r
sst <- rzarr::zarr_lazy(rzarr::zarr_example(example = "ostia"), "sea_surface_temperature")
zplot(sst, index = list(lon = 30), time_step = 1,
      interpolate = "bilinear", cmap = "thermal",
      contours = 20, contour_labels = TRUE)
```

![Native and bilinear temperature displays with dates omitted from 11 to 13 November and missing measurements on 22 November](img/time.png)

In the [worked example](gallery/time.html) we removed three dates and set the measurements of another day to missing, so that you can compare the two. The original OSTIA section is complete.

The default, `interpolate = "native"`, draws every cell in one colour. For a continuous variable such as temperature, you may prefer `"bilinear"`, which interpolates between the measurements before the colours are assigned. It changes only the display. The data, colour limits, contours and masks stay the same. Interpolation stops at gaps in time and at the outermost centres, and a cell next to a missing measurement keeps its original value. Always use native cells for categories and for the results of statistical tests, because a value halfway between two classes has no meaning.

## Stippling, hatching and cross-hatching

Dots and lines can mark the cells that satisfy a condition, without hiding the colours beneath. In the [OSTIA example](gallery/patterns.html) we use dots for warm water and hatching for cold water. The condition is written as a function of the field, and you provide the text for the key.

```r
sst <- rzarr::zarr_lazy(rzarr::zarr_example(example = "ostia"), "sea_surface_temperature")
mark <- function(p) {
    warm <- zstipple(p, function(z) z >= 24, "24 °C or warmer",
                     spacing_mm = 1.8, diameter_mm = 0.42)
    zhatch(warm, function(z) z < 19, "Below 19 °C", colour = "white",
           spacing_mm = 2.1, width_mm = 0.18, angle = 45, alpha = 0.9)
}

day <- zplot(sst, at = list(time = "2019-11-15"), cmap = "thermal",
             limits = c(16, 28), contours = 21, contour_labels = TRUE)
section <- zplot(sst, index = list(lon = 30), cmap = "thermal",
                 limits = c(16, 28), contours = 21, contour_labels = TRUE)
zfigure(mark(day), mark(section), ncol = 2, share = TRUE)
```

![Stippling at or above 24 °C and hatching below 19 °C on an OSTIA map and latitude–time section](img/patterns.png)

Use `pattern = "cross"` in `zhatch()` for lines in two directions. Be careful with regularly spaced dots, because a narrow patch may fall between two dots. If you need a dot in every selected cell, use `placement = "cell"` in `zstipple()`. The marks stop at the edges of the selected cells. In PDF and SVG files they are part of the image of the field, whereas contours and labels are drawn separately. Check fine patterns at the final size and resolution.

You can also mark the results of a statistical test. First do the test in R, and then supply a logical array with the result. State the test in the key. In the example below, `change` and `adjusted_p` must have the same coordinates and the same coordinate reference system (CRS).

```r
# Template. Supply two matrices with coordinates `axes`.
field <- zplot(change, coords = axes, cmap = "anomaly", limits = c(-2, 2))
zstipple(field, adjusted_p < 0.05, "Adjusted p < 0.05",
         coords = axes, assume_same_crs = TRUE)
```

If the mask is in a NetCDF file or Zarr store, give its path as `where` and the name of the binary mask as `variable`, and select the part that you need with `at` or `index`. **zplot** checks that the mask and the field have the same cell centres, boundaries and other coordinates. Sometimes the files do not state the CRS. Set `assume_same_crs = TRUE` only after you have confirmed that they are the same. If your mask is an ordinary matrix without coordinates, `by_position = TRUE` confirms that its rows and columns have the same order as `field$z`, where the first row has the smallest *y* coordinate.

The patterns are drawn beneath the contours, in the order in which you add them to the figure. A mask can be true, false or unknown, and only the true cells receive marks. Cells with a missing measurement are left unmarked by default. To mark missing data, use `zhatch(field, is.na, "Missing measurement", include_missing = TRUE)`.

## Compare dates, depths or ensemble members

```r
sst <- rzarr::zarr_lazy(rzarr::zarr_example(example = "ostia"), "sea_surface_temperature")
dates <- as.Date(c("2019-11-01", "2019-11-15", "2019-11-30"))
fig <- zplot(sst, ncol = 3,
               at = list(time = dates, lon = c(10.5, 13.5), lat = c(-18.5, -15.5)),
               titles = c("1 November", "15 November", "30 November"),
               cmap = "thermal", contours = 20, limits = c(16, 28))
fig
```

![Daily OSTIA sea surface temperature at the Angola–Benguela front on three dates in November 2019](img/sequence.png)

Three or more values in `at`, such as `at = list(time = dates)`, draw one panel for each date in the order you specify. A vector of two values is a range, so `at = list(time = range(dates))` selects all dates in the interval. Write `at = list(time = list(first, last))` or `as.list()` to compare two dates. Use `index = list(time = 3)` for the third date alone. With `index = list(time = c(3, 1))` you draw the third date and then the first. The panels have the same colour scale. A date without any measurements keeps its place, and its scale comes from the other panels. Set `share = FALSE` if you want a separate scale for each panel, and supply `limits` if one of these panels is empty.

To add a station record to the three maps, pass the figure and the time series to `zfigure()`. The maps occupy the first three positions in a two-by-two grid and share one colour bar. The station record occupies the lower right. To keep all three maps in one row above the time series, use `zlayout(fig, station, ncol = 1)`.

```r
station <- zplot(sst, at = list(lon = znear(11.025, 0.001),
                               lat = znear(-17.025, 0.001))) |>
  zlabels(title = "Fixed station")
zfigure(fig, station, ncol = 2, font = 9)
```

To align the left and right edges of the map row with the station plot below, use `zlayout(c("A", "B"), A = fig, B = station, align = TRUE)`. The maps retain their aspect ratios. In the [worked example](https://ajsmit.github.io/zplot-pages/gallery/aligned.html), two global maps share a colour bar above a section with a longer axis title.

Panels with different axes, such as a map and a section, can use the same colour key. When you combine separate fields with `zfigure(..., share = TRUE)`, **zplot** checks that their units agree. You must convert kelvin to degrees Celsius before combining them in one figure. If the units are missing, supply them with `units`, and use `units = "1"` for a variable without dimensions. Set `assume_same_units = TRUE` only after you have checked the units yourself.

Before you subtract one field from another, make sure that their cells agree. `zalign(field, reference)` compares the centres, edges, calendars and CRS, and returns the first field with its axes in the order of the second. R arrays have no CRS unless you add the `crs` attribute. If the CRS of either field is unknown, check the sources, and then confirm that they agree with `assume_same_crs = TRUE`. The function does not compare the dates, depths or other dimensions that you fixed, so check these coordinates separately.

### Compare stations over the same dates

Fix the longitude and repeat the latitude to follow the temperature at several points along a meridian. Time is the only dimension that varies within each panel.

```r
zplot(sst, at = list(lat = c(-16.025, -17.025, -18.025), lon = 11.025),
        ncol = 1) |> zlabels(ylab = "SST (°C)")
```

For stations on different meridians, give one longitude and latitude per row. The measurements stay in the OSTIA array. A common time interval applies to every row.

```r
sites <- data.frame(
  site = c("Northern", "Central", "Southern"),
  lon = c(11.025, 11.525, 11.775),
  lat = c(-16.025, -17.025, -18.025)
)
period <- list(time = as.Date(c("2019-11-01", "2019-11-30")))
temperature <- list(reference = 20)
zplot(sst, locations = sites, at = period, annotations = temperature,
      layout = list(ncol = 1, share = "both"))
zplot(sst, locations = sites, at = period, annotations = temperature,
      layout = list(mode = "overlay", locator = TRUE))
```

The three records have equal plotting heights. Each shared axis has one title and the gridlines continue at the same positions in each panel. Use `inner = TRUE` to repeat the tick labels and axis titles.

Use `share = "x"` to give each station a separate temperature range. The automatic locator requires **sf** and **maps**. For a station between cell centres, set `tolerance` in degrees on each geographic axis. Check the selected coordinates in `fig$panels[[1]]$selection` after assigning the result to `fig`.

## Work from a NetCDF file

In this example we fix the month and the longitude, and keep latitude and depth. The depths come from the file, so the spacing in the figure is correct even when the layers differ in thickness. Depth increases downwards.

```r
nc <- rzarr::zarr_example_netcdf("profiles")
zplot(nc, variable = "temperature", index = list(time = 1, lon = 2),
      cmap = "tide") |> zlabels(label = "Potential temperature (K)")
```

![January and July GODAS potential temperature sections at 13.5 degrees east](img/depth.png)

You need the **ncdf4** package to read a NetCDF file. Here we use **rzarr** only to find the example file. For your own data, replace `nc` with the path to your file.

## Pressure, depth and model calendars

![January and July air temperature on pressure surfaces along 30 degrees west](img/atmosphere.png)

These sections use the [NOAA monthly air temperature file](https://psl.noaa.gov/thredds/dodsC/Datasets/ncep.reanalysis.derived/pressure/air.mon.ltm.1991-2020.nc.html). Its longitudes run from 0° to 357.5°, so 30°W is 330. The pressure is in millibars, which are the same as hectopascals. All the pressure levels in the file are shown. Over high mountains, some of these levels are below the surface of the land, so interpret the temperatures there with care.

```r
# Download the file to the working directory first.
zplot("air.mon.ltm.1991-2020.nc", variable = "air",
      at = list(lon = 330), index = list(time = 1),
      cmap = "thermal", contours = c(-60, -40, -20, 0)) |>
  zlabels(ylab = "Pressure (hPa)", label = "Air temperature (°C)")
```

Pressure and depth increase downwards unless the file states otherwise in the `positive` attribute of the Climate and Forecast (CF) conventions. For local NetCDF files and Zarr stores, **zplot** uses the attributes and the cell boundaries in the file. An R array has no such information, so describe each of its axes with `zcoord()`.

```r
level <- zcoord(c(1000, 850, 700), "hPa", "air_pressure",
                bounds = c(1050, 920, 810, 620))
day <- zcoord(c(0, 1, 2, 5), "days since 2001-02-28", calendar = "360_day")
field <- matrix(1:12, nrow = 3)
axes <- list(lev = level, t = day)

zplot(field, coords = axes)
zplot(field, coords = axes, at = list(t = "2001-02-30"))
```

Some climate models use a calendar in which every month has 30 days, so 30 February is a valid date. In this example the interval between 30 February and 3 March is three days, and **zplot** keeps the correct spacing. The second command selects the profile for 30 February. If your data are in a Zarr store, supply the path or an unchanged lazy variable to keep the original attributes of the coordinates. A variable that you have already collected or changed has only the metadata that **rzarr** kept.

## Maps and exports

A degree of longitude becomes shorter towards the poles. With the default, `aspect = "auto"`, `zplot()` adjusts the width of the map with the cosine of its middle latitude. A window of 4° by 4° is square at the equator, and at 60° latitude it is half as wide as it is tall. This is the spherical [equidistant cylindrical approximation](https://proj.org/en/stable/operations/projections/eqc.html). The scale is calculated again when you select a different range of latitudes, and the proportions stay the same when you resize the page.

![A 100 km contour at the equator, 17°S and 60°N in windows of four degrees on each axis](img/aspect.png)

The [map](gallery/aspect.html) and [contour](gallery/contours.html) examples calculate distances on a sphere and use the elevation matrix that comes with R.

Use `aspect = "equal"` if you want a degree to have the same length along both axes. For a large region or high latitudes, this simple adjustment is insufficient and you should choose a projection with `zmap()`. Profiles and time sections fill the available space.

A survey grid in metres has no latitude to correct. For a plain matrix, or a field with axes such as *x* and *y* or easting and northing, one unit has the same length along both axes. The coordinates must be numeric and recorded in one unit. A table with easting and northing columns follows the same rule. For a matrix that describes no positions, such as species by site, `aspect = "fill"` uses the whole panel. A map with longitude and latitude refuses this setting.

Long titles, axis labels and legends are divided over several lines when there is too little space. For mathematical notation use an R expression, *e.g.* `ylab = expression(Delta*T~(degree*C))`. Panels in the same row have the same space for titles and legends, so their axes are aligned.

`zmap()` draws a projected map from a field with longitudes and latitudes in degrees. Name the two dimensions `lon` and `lat`, or `longitude` and `latitude`. If they have other names, add the CF standard names or units such as `degrees_east` and `degrees_north`. **zplot** assumes the WGS84 datum if the field has no CRS, so supply `source_crs` if yours is different. The field, contours, coastline and graticule are all projected in the same way, and the two axes have equal scales.

```r
lat <- seq(-89.5, 89.5)
lon <- seq(-179.5, 179.5)
values <- outer(lat, lon,
                function(lat, lon) cos(lat * pi/180) * sin(lon * pi/180))
world <- zmap(values,
              coords = list(lat = lat, lon = lon),
              projection = "robinson", cmap = "anomaly") |> zlabels(label = "Example field")
zsave(world, "world.png", width_mm = 180, height_mm = 110, dpi = 300)
```

Which projection should you use? For the whole world, choose `"equalearth"`, `"robinson"` or `"mercator"`, and set `central_longitude = 180` to place the Pacific in the centre. Mercator maps end at 85° north and south. For the poles there are two stereographic projections, which show the latitudes beyond 60° where the data are available.

![Southern Africa and the Southern Ocean in January on Lambert conformal conic and south polar stereographic maps](img/projections.png)

Both panels of the [NOAA ERSST v5 example](gallery/projections.html) show the same January climatology with the same colour scale. The white disc at the South Pole is beyond the last edge of the grid at 89°S. Grey cells are within the grid but have no temperature.

```r
# Reuse a global field with longitude and latitude centres in degrees.
regional <- zmap(world, projection = "lambert", extent = c(-6, 54, -57, -15))
polar <- zmap(world, projection = "south_polar", central_longitude = 20)
zfigure(regional, polar, ncol = 2, share = TRUE, assume_same_units = TRUE)
```

For a regional map, choose `"lambert"` (Lambert conformal conic) or `"laea"` (Lambert azimuthal equal area). Both are centred on your region. For the conic projection you can also set `standard_parallels`, the two latitudes at which the scale is correct. If you need a different projection, supply a projected EPSG code or a complete CRS.

Give the `extent` in the order west, east, south, north. A window in the Pacific can extend from 150° to 210° if the central meridian is 180°. You can crop the map again in projected units with `projected_extent = c(xmin, xmax, ymin, ymax)`. If you want to compare dates, use the same projection and limits for every map. Both settings affect only the display. To read fewer data, use `at` or `index`.

A global grid must have only one column for each longitude. Some files repeat the first column at the end, and `zcyclic()` removes the duplicate. On a complete 360° grid, contours and interpolated colours continue across the line where the two ends join. `zinterrupt()` divides a global map into several projected panels, and `zmesh()` draws cells from the positions of their corners.

### Coordinate labels on projected maps

For automatic labels, set the longitude and latitude intervals in degrees and choose the labelled edges. On the Lambert map, try moving the labels from the bottom and left to the top and right. Use `labels = "dms"` for degrees, minutes and seconds.

```r
zcartography(regional, labels = "degrees", interval = c(20, 10),
             sides = c("top", "right"))
```

Use `frame = "graduated"` to mark the positions where grid lines cross the map boundary. With `frame = TRUE`, the alternating bands have equal lengths along the outline and serve as decoration. For rectangular maps with bands at geographic intervals, use `zframe()`.

You can label a projected grid in metres. Here we crop the map to a 200 km square around the Cape Peninsula and draw ticks every 50 km. The easting and northing labels retain their coordinates when you rotate the map.

```r
cape_grid <- zbasemap(
  projection = 32734, extent = c(17, 23, -36, -31),
  projected_extent = c(200000, 400000, 6120000, 6320000),
  graticule = FALSE
)
zcartography(cape_grid, labels = "metres", metric_interval = 50000,
             frame = "graduated")
```

For different intervals on each axis, supply the easting interval first, e.g. `metric_interval = c(50000, 25000)`. The [Cape coast example](gallery/boundaries.html) compares angular and metric grids. To label an interrupted map, pass the figure from `zinterrupt()` to `zcartography()`.

On a full polar map, `zcartography()` places longitude labels around the rim by default. Use `sides` to select sectors of the rim. To turn the text along the rim or place latitude labels on a particular meridian, use `labels = "none"` and draw the labels with `zmark()`. Supply positions in longitude and latitude, offsets in millimetres and angles in degrees anticlockwise from horizontal.

In the [worked example](gallery/projections.html), set `signed_example <- TRUE` and rerun the script. Compare 30°S with −30°, then look at the tilted longitudes on the Lambert map and the horizontal labels inside the polar circle. To try one change at a time, leave `signed_example` set to `FALSE` and edit the settings at the top of the script.

### Which labels fit on the map?

For polygons, pass the features directly to `znames()`, as in `map |> znames(districts, labels = "district", leader = TRUE)`. The label point lies inside the largest part of each district in the displayed projection. A leader connects a displaced name to its district. By default, polygon names stay centred on their label points. Split polygons that cross the projection cut or supply a point for each label.

When space is limited, use `priority` to choose which names appear first. Priorities apply across all `znames()` layers. An offset fixes the centre of a label in millimetres relative to the station. With `leader = TRUE`, zplot can search farther from the station and draw a line to the label.

To try a label on the left before trying the right, use `preferred_mm = rbind(c(-12, 0), c(12, 0))`. The offsets place the label centre 12 mm from the feature. If both positions are occupied, zplot searches the usual positions. With an sf table and `id = "code"`, a list such as `preferred_mm = list(CT = rbind(c(-12, 4), c(12, 4)))` applies only to feature CT. Use `lettering = "as_supplied"` for relief names such as “Lion’s Head” when you want to keep the original case and spacing.

```r
iceland <- zbasemap(projection = "lambert", extent = c(-26, -13, 63, 67))
towns <- subset(maps::world.cities, country.etc == "Iceland" &
                name %in% c("Reykjavik", "Akureyri"))
iceland <- znames(iceland, towns$long, towns$lat, towns$name, leader = TRUE)
report <- zsave(iceland, "towns.pdf", 85, 75, label_report = TRUE)
subset(report, status == "skipped")
```

The report includes names, visible sites, projected coordinate labels and individual contour label attempts. A contour can have several entries where the line breaks or a label repeats. The positions are in millimetres from the lower left of each plotting area. Use `reason` to see which constraints prevented placement. Fixed offsets take precedence, so inspect the exported map for overlaps after moving a name by hand.

The [Iceland example](gallery/label-placement.html) combines simulated wind barbs and labelled isobars. It shows how a change in page width affects label placement.

## Optional packages

| Operation | Packages |
| --- | --- |
| Draw panels, contour lines and PDF figures | R, grid and Rcpp |
| Fill contour bands | isoband, plus ragg for rasterised polygons |
| Read NetCDF | ncdf4 |
| Label and select model dates | CFtime (1.7.0 or later) |
| Read Zarr | [rzarr](https://ajsmit.github.io/rzarr-pages/) and jsonlite for encoded floating-point fill values in Zarr 3 |
| Project a map and draw the default coastline | sf and maps |
| Draw Natural Earth layers with `coast = FALSE` | sf and digest |
| Export PNG or TIFF | ragg |
| Export SVG | svglite |

Install only the packages that you need, or all of the optional CRAN packages with `install.packages(c("CFtime", "isoband", "jsonlite", "ncdf4", "sf", "maps", "ragg", "svglite"))`. The size of a figure is in millimetres, and `dpi` sets the resolution of the image. In PDF and SVG files, the lines and labels remain sharp at any size.

## Reusable base maps

**zplot** includes land, coastlines, rivers, lakes and international boundaries from [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) at a scale of 1:110 million. If **sf** and **digest** are installed, you can draw a world map without an internet connection.

```r
world <- zbasemap(coast = FALSE, graticule = FALSE) |>
    zearth(layers = c("land", "rivers", "lakes", "borders", "coast"))
world
zmap_sources(world)[, c("layer", "scale", "version")]
```

For a regional map, use 1:50 million or 1:10 million, which include more of the small islands. The scale affects only the outlines, and your data remain on their original grid.

![Fiji across 180 degrees at three coastline scales](img/fiji.png)

You need to download the layers only once. Set `download = TRUE` the first time that you use `zearth_data()`. After that **zplot** uses the local files, and it stops if a file is missing or has changed (it compares the SHA-256 digest of each file with the recorded value). The files are stored in `tools::R_user_dir("zplot", "cache")` unless you choose another directory with `cache`, and they remain there until you delete them yourself. A saved map contains its outlines, so you can draw it again without the files.

```r
land <- zearth_data(scale = 10, layers = c("land", "rivers", "lakes", "borders", "coast"),
                    download = TRUE)
zbasemap(projection = "mercator", extent = c(28, 39, -6, 4),
         coast = FALSE, graticule = FALSE) |>
    zearth(land, colours = c(land = "#F7F4E9", lakes = "#93CAD7")) |>
    zframe(style = "plain", interval = 1, label_interval = 2, grid = TRUE)
```

![Lake Victoria with surrounding rivers, lakes and international boundaries](img/victoria.png)

You can also draw the depth of the sea in shaded bands. [Natural Earth bathymetry](https://www.naturalearthdata.com/downloads/10m-physical-vectors/10m-bathymetry/) is available at 1:10 million, and you select the depths in metres. These contours have been simplified, and the 200 m contour includes a buffer along the coast. They are suitable as a background, but use the original depth measurements for an analysis.

```r
zbasemap(projection = "mercator", extent = c(14, 30, -39, -29),
         coast = FALSE, graticule = FALSE) |>
    zearth(scale = 10, depths = c(200, 1000, 3000, 5000), download = TRUE) |>
    zframe(interval = 1, label_interval = 2)
```

![Generalised depth bands around the Agulhas Bank](img/agulhas-bank.png)

The examples for the [Agulhas Bank](gallery/agulhas-bank.html), [Lake Victoria](gallery/victoria.html) and [Fiji](gallery/fiji.html) show how to add towns and choose your own colours. The scripts download the Natural Earth files that they need.

## Coastlines, stations and map frames

![Missing observations in a simulated survey of the Gulf of California](img/layers.png)

In a survey map, we must distinguish a missing observation from a measured value of zero. `zmissing()` adds cross-hatching to the missing cells, and zeroes keep their colour. If some cells were never part of the survey, supply a logical `domain` to limit the hatching to the survey area. Then use `zlayer()` to add the land, the survey track or the stations. Every layer is drawn with its own CRS. An optional column called `site` provides names or numbers for the stations, and their placement takes account of the other points and labels in the same layer.

```r
# Template. Supply a matrix, its coordinates and two sf objects.
zmap(z, coords = list(lat = lat, lon = lon), projection = "mercator",
     coast = FALSE, graticule = FALSE) |>
    zmissing(label = "Missing observation") |>
    zlayer(land, label = "Land", fill = "#D4D2D0") |>
    zlayer(stations, source_crs = 4326, label = "Station") |>
    zframe(interval = .1, label_interval = .5)
```

The input data are defined in the scripts for the [survey](gallery/layers.html) and [Australia](gallery/frame.html). For the map of Australia, use `zframe(interval = 2, label_interval = 10, width_mm = 1.65)`. The divisions of the frame follow longitude and latitude on geographic, Mercator and equidistant cylindrical maps. Use `style = "plain"` for a single line. A polygon that surrounds one of the poles must be split before you add it to the map.

![January sea surface temperature around Australia with two-degree frame divisions](img/frame.png)

## Topographic sheets

On the [Cape Town sheet](https://ajsmit.github.io/zplot-pages/gallery/peninsula.html), the contours show elevation in metres. The grey tones show illumination from the north-west. Both come from the same smoothed grid. The coloured bands along the coast indicate distance from the shore and give no information about water depth.

For a street plan, supply the map limits in metres from west to east and south to north. The following example uses two fictional streets in Universal Transverse Mercator zone 34 south.

```r
roads <- sf::st_as_sf(data.frame(
  highway = c("primary", "secondary"),
  name = c("Main Road", "Park Street"),
  wkt = c("LINESTRING(250000 6200200, 251000 6200600)",
          "LINESTRING(250600 6200000, 250600 6200800)")
), wkt = "wkt", crs = 32734)

plan <- zbasemap(bounds = c(250000, 251000, 6200000, 6200800),
                 crs = 32734, background = "ivory") |>
  znetwork(roads, labels = c("Main Road" = .3, "Park Street" = .73)) |>
  zsymbol(250300, 6200550, "museum", size_mm = 5)

sheet <- zsheet(plan, "Street plan", scale = 5000, ticks = 200,
                key = c(road = "Main road", museum = "Museum"))
zsave(sheet, "streets.pdf", 297, 420)
```

The number beside each street name places the label along the longest visible section. For Main Road, 0.3 places the name 30% of the way from the western end. Check junctions and neighbouring labels at print size. A kilometre on the grid spans 200 mm at 1:5,000. Print at 100% to preserve the scale.

### Building the geographic layers in R

In the [cartography workshop](https://ajsmit.github.io/zplot-pages/tutorials/cape-town.html), the shaded relief begins with twenty elevation tiles. `zelevation()` joins adjacent tiles before calculating elevations on a projected grid. For an existing GeoTIFF, import a band with `zmap_data()` and draw the result with `zplot()`. Use `zmap_sources()` to check the units and input files.

For a street plan, import a regional OpenStreetMap file with `zosm()`. A 100 m path occupies 10 mm at 1:10,000 and about 1.33 mm at 1:75,000. Use `zfeatures()` to set a minimum printed length, then inspect the selection before drawing. The choice depends on the purpose of the map. Retain a short path by identifier when the path connects two important routes.

`zwater()` uses a known point to identify the water side of a shoreline. Check the result near islands and harbour walls before adding the coastal tints with `zshore()`. The same procedure works for a lake.

### Link a map to a surface profile

On the [Hawaiʻi sheet](https://ajsmit.github.io/zplot-pages/gallery/hawaii-profile.html), a line from A to B crosses the ocean floor and the island. Use `zprofile()` with a projected elevation field in metres. Each pair of coordinates gives a vertex. The distance axis follows the route, including any bends.

```r
xy <- list(northing = 1:87 * 10, easting = 1:61 * 10)
terrain <- zplot(volcano, coords = xy, x = "easting") |> zdeclare(units = "m") |>
  zdeclare(crs = 32734)
section <- zprofile(terrain, c(40, 300, 550), c(100, 400, 710),
                    spacing = 10, exaggeration = 3)
zsheet(terrain, "A bent transect", profile = section)
```

The small example uses an illustrative grid reference. For a survey, use the source coordinate system and state the vertical datum. For depths increasing downwards, set `positive = "down"`. The plot shows elevation and `section$transect$value` retains the original depth values.

To indicate surface units, supply the labels of filled polygon layers in `layers`. Include labelled lines to mark intersections. Inspect `section$intersections` for distances in metres. You can use `ztransect()` with `spacing` to extract samples without drawing the profile.

### Check a profile at publication size

How much space separates two mapped faults on paper? When you request a layout report for a map sheet or a profile, zplot measures the horizontal gap between the edges of the printed strokes. For a surface unit, the report gives its horizontal length. A negative gap indicates overlapping strokes.

Try the following calls after creating `section` and `art` in the [Hawaiʻi example](https://ajsmit.github.io/zplot-pages/gallery/hawaii-profile.html).

```r
# Template. Supply `section` and `art` from the Hawaiʻi example.
proof <- zsave(art, "check.pdf", 297, 420, layout_report = "check")
subset(proof$profiles, crowded)
zenlarge(section, 210, 180)$candidates
pair <- zenlarge(section, x = c(119, 130), approve = TRUE)
zsave(pair, "faults.pdf", 210, 180)
```

Use `clearance_mm` in `zprofile()` to change the default of 0.5 mm. The check covers complete visible intervals and consecutive line marks. A polygon that touches the route at one point appears in the intersections table as a contact. The enlarged view retains the original distance from A in kilometres, including travel around bends. The input grid still limits the detail in the elevation profile.

## Detailed maps on A4

![Cyclonic and anticyclonic daily paths longer than 365 days](img/eddies.png)

`zbasemap()` draws a map without any data, to which you can add lines and points. The [eddy example](gallery/eddies.html) shows tracks from the [AVISO+ META4.0 delayed-time atlas](https://doi.org/10.24400/527896/a01-2026.001). Each line connects the daily positions within one segment of an eddy network. The two maps together are 180 mm wide and fit on an A4 page. The tracks and coastlines remain sharp when you enlarge the PDF.

```r
# Template. Supply two maps as `a` and `b`.
pair <- zfigure(a, b, ncol = 2, font = 8)
zsave(pair, "paths.pdf", width_mm = 180, height_mm = 73)
```

![Six simulated coastal fields with the same coastline and rivers](img/coast.png)

If every panel shows a different variable, each one needs its own colour scale. In the [coastal example](gallery/coast.html) we use `key = "right"` in `zmap()` to place a scale beside each map. All the maps have the same extent, so we label only the outer edges, with `sides` in `zframe()`.

## How data become pixels

What happens between the data file and the figure? First, **zplot** makes the selection and reads only the values it needs, in blocks of up to one million values. You can change the size of the blocks with `block_cells`. A panel can have up to 20 million cells. Remember that the output image, the coordinates and any calculations on the data also need memory.

For a preview with at most 480,000 cells, set `sample = 800 * 600`. The two axes shrink by a common factor before rounding. A narrow grid may change shape, and successive steps may differ by one source cell. Inspect `p$provenance$sample` for the resulting dimensions. To set the dimensions separately, use `sample = c(lon = 800, lat = 400)`. **zplot** divides each axis into groups of neighbouring cells and reads only the middle one (or the lower of the two in the middle). The contours and automatic colour limits are also calculated from this sample. Narrow features and extreme values can disappear, so always inspect the complete data before you draw a conclusion.

Next, **zplot** finds the cell that contains the centre of each pixel. If the file has cell boundaries, they are used. Each centre must be inside its boundaries, and neighbouring cells must share an edge. Only time may have gaps. Without boundaries, the edges are halfway between the centres, and the outer cells extend by half of the nearest interval. If there are fewer pixels than cells, a narrow feature may be missed. The contours are always calculated from the data that you selected, whatever the size of the image.

Most files store time as the number of days, hours, minutes or seconds since a reference date. **zplot** converts these numbers to dates or date-times. With the **CFtime** package it also understands model calendars of 360 days, 365 days (`noleap`) and 366 days (`all_leap`). If your file has another calendar or unit, select the time by its position.

**zplot** has four palettes, namely `thermal`, `tide`, `forest` and `anomaly`. Use `anomaly` for differences around zero. If the limits on either side of zero are unequal, `zscale(p, midpoint = 0)` places the middle colour at zero. Before you use one key for several panels, check their units again, especially if you calculated one of the fields.

## Working with a field

You can interpolate the colours without changing the data. Choose `"nearest"`, `"bilinear"` or `"cubic"` for `interpolate` in `zplot()`. The contours and masks still use the original values. The cubic method also uses the slopes between neighbouring cells, and it changes to linear interpolation where the two ends of a global grid join. Maps of categories accept only native or nearest-centre display.

Sometimes we do want to change the data. `zsmooth()` replaces each value with a summary of its neighbourhood, and `zregrid()` calculates values on a different grid. Both return a new panel and keep the original, so you can compare them side by side.

```r
library(zplot)
field <- zplot(volcano,
               cmap = "forest", contours = seq(100, 190, 10),
               index_contours = c(120, 150, 180)) |> zdeclare(units = "m") |>
  zlabels(label = "Elevation (m)")
filtered <- zsmooth(field, width = 1.2, method = "gaussian")
coarse <- zregrid(field, x = seq(2, 59, 3), y = seq(2, 86, 3),
                  method = "area", support = 0.8)
zfigure(field, filtered, coarse, ncol = 3, share = TRUE)
```

How large is the neighbourhood? For the Gaussian method, `width` is the standard deviation, and for the mean and the median it is the radius. The neighbourhood becomes smaller at the edge of the grid. Missing cells stay missing. If there is a fault or a narrow peninsula in your study area, give each side a different integer code in `region`, so that they are smoothed separately. A strip of missing cells alone will not keep the two sides apart, because the neighbourhood can extend across the gap.

The correct method for a new grid depends on your variable. Use `"area"` for a rate or a temperature, since we want the mean over each new cell. Use `"total"` for an amount that was already added up over the cell, such as a number of animals. For categories, use `"mode"` for the most common class, or `"fraction"` for the share of one `code`. The result includes a coverage matrix, which gives the fraction of each new cell with valid data. The axes of the new grid must increase. If you specify only a spacing, incomplete cells at the edge are left out. Supply the edges yourself if you want to keep a smaller cell at the end.

These calculations are done in memory on the part of the data that you selected. For a large dataset, the [**rzarr** example](gallery/regrid.html) filters and regrids the data before drawing. If your grids are projected or irregular, use `zoverlap()`, which calculates the overlap between polygons. Choose an equal-area CRS for this purpose, and check the coverage near the edge where the map is cut. You can use the same weights again only if both grids and the mask are unchanged.

## Maps and sections

![California buoy measurements, gridded temperatures and simulated currents](img/coastal07.png)

The [California example](gallery/coastal07.html) combines buoy measurements with gridded NOAA observations for 23 July 2021. Five stations reported the water temperature and six reported the wind. The currents in panel (e) are simulated and show how projected arrows are drawn. All the panels have the same extent, Mercator projection and Natural Earth coastline.

Before you run the code for the map below, download the two Natural Earth layers with `zearth_data(10, layers = c("land", "coast"), cache = "CACHE", download = TRUE)`. Replace `"CACHE"` with a directory on your computer. You need to do this only once.

![Oblique survey cells and current vectors off southern Africa](img/swath.png)

For a warped Cartesian grid, supply the original node matrices to `zmesh(z, x = X, y = Y, registration = "node")`. Adjacent rows and columns define the triangles, so a concave boundary stays intact. Supply `faces` for an existing triangulation. For a geographic grid, use `lon` and `lat`.

`zmesh()` draws cells from the positions of their corners, or from a list of vertices and a matrix that defines the faces. For node measurements, the default colour represents the mean of each triangle. Use `interpolate = "linear"` for a continuous field, or `zbands()` for filled intervals. Interpolation uses the original node values before colour mapping. A triangle with a missing vertex remains unmeasured.

The other functions for maps have specific uses. `zrotate()` rotates a projected map but keeps the text horizontal, `zcoast_labels()` numbers sections of a coast, and `zhatch()` fills polygons with hatching and leaves any holes empty.

```r
# Needs the two Natural Earth layers in "CACHE".
x <- seq(11, 24, length.out = 30)
y <- seq(-38, -28, length.out = 24)
east <- outer(y, x, function(y, x) -cos(x / 2) * sin(y))
north <- outer(y, x, function(y, x) sin(x / 2) * cos(y))
speed <- zplot(sqrt(east^2 + north^2), coords = list(lat = y, lon = x), cmap = "tide") |>
  zlabels(label = "Simulated speed (m/s)")
zmap(speed, projection = "mercator", coast = FALSE) |>
    zvectors(east, north, reference = 1, length_mm = 5) |>
    zearth(scale = 10, layers = c("land", "coast"), cache = "CACHE") |>
    zframe(interval = 1, label_interval = 2)
```

The current mapping lesson, `vignettes/flow-coordinates.Rmd` in the package source, shows how to locate a velocity on a grid with descending latitudes, interpret the reference arrow and convert both components from km/h to m/s.

For a rotated grid, pass the geographic position of the rotated north pole as `pole = c(longitude, latitude)` to `zvectors()`, `zbarbs()` or `zstream()`. Use rotated coordinates and components along the grid axes. With `zstream(colour = NULL)`, colour varies with the local speed along each path.

Velocity components show where the water or air is going. Winds are usually reported by the direction from which they come. Supply these bearings to `zbarbs()`, or set `bearing_type = "from"` in `zvectors()`. If the axes of your grid do not point east and north, provide the `angle` between the two directions. Streamlines show the flow at a single moment, so they are not the paths of particles in a changing flow. Their accuracy depends on the integration step, which is in coordinate units or degrees of latitude. Halve the step and see whether the lines change, and use short steps near narrow barriers. The default starting points form a regular grid, so the same streamline may be drawn more than once.

![Wind barbs, streamlines, wind rose and sounding](img/weather.png)

If your wind observations were made at irregular intervals, give `zrose()` the duration of each one as a weight. The percentages include calm conditions by default. `zpolar()` assumes that a full circle is 360 units. Use `period = 24` for the hours of a day, or `period = 180` for an orientation without a direction, such as the strike of a fault. For profiles of the atmosphere use `zskewt()` with the pressure in hPa, and for temperature and salinity in the ocean use `zts()`.

![Groundwater maps and a geological section with deviated boreholes](img/geology.png)

Can we interpolate groundwater levels across a fault? The [simulated groundwater survey](gallery/geology.html) compares a map that ignores the fault with one in which each side is interpolated separately. The wells and the search radius are the same. The section shows four inclined boreholes, for which the distance along the hole is longer than the vertical depth below the surface. The gap in the second borehole is missing core.

![Elevation and slope of Maunga Whau](img/terrain.png)

Pass a **terra** raster or a **stars** object to `zplot()` or `zmap()` and select a time or layer with `at` or `index`, as for any other array. The cell edges, units and coordinate reference system (CRS) come from the grid. Pass a GeoTIFF path to `zplot()` directly. Use `zmap_data()` to record the source or supply a known missing CRS. For other formats supported by GDAL, use `zplot(terra::rast(file, guessCRS = FALSE))`. To use your grid in other software, save it as a GeoTIFF with `zwrite_gis()`. Polygons and contour lines can be saved as a GeoPackage. Surfer grids often do not include a CRS. When you want a finished page with axes and a legend, use `zsave()` instead.

`zgrid()` interpolates from scattered samples, and needs projected coordinates. For ordinary kriging, supply a variogram, and the result will include the kriging variance. To keep the two sides of a fault apart, give the samples and the new grid the same region codes. Drawing a fault with `zline()` adds it to the map but does not affect the interpolation.

### One route for a map and a geological section

In the [Howard Mountain workshop](https://ajsmit.github.io/zplot-pages/gallery/howard.html) we project two inclined boreholes onto the same line used to sample terrain. The terrain grid and both collar elevations refer to the North American Vertical Datum of 1988 (NAVD 88). A grid cell represents a finite area. Its elevation can differ from the survey measurement at the collar. Keep both elevations.

```r
# Template. Supply the terrain map, route, boreholes and observations of the workshop script.
terrain <- zprofile(map, route, spacing = 1, datum = "NAVD 88")
section <- zsection(holes, structures = obs, surface = terrain, trace_m = 4)
zsheet(map, "Fractures beneath Howard Mountain", profile = section, profile_mm = 116)
```

The workshop script creates `holes` with `zborehole(section = terrain)`. Both axes of the geological section use metres. The horizontal axis of a separate `zprofile()` drawing uses kilometres. Inspect `section$structures` for along-route distances, lateral offsets and apparent dips. The short strokes describe local orientation. Correlating fractures between boreholes requires additional evidence.

### Coastlines, depth bands and geological map units

Use [depth bands](https://ajsmit.github.io/zplot-pages/gallery/isobaths.html) to distinguish intervals of scientific interest. Positive-down measurements and signed elevations require different treatment. For signed elevations, `positive = "up"` masks values above the reference and converts the rest to positive depths. Supply a water mask where inland depressions occur below that reference.

```r
# Template. Supply a depth map in metres and land polygons.
sea <- zdepth_bands(map, c(200, 500, 1000, 2000),
                    datum = "EGM2008", positive = "down")
sea <- zlayer(sea, land, fill = "ivory", generalise_mm = 0.14)
```

Use `generalise_mm` for disjoint shoreline polygons or lines on a projected metric grid. The geographic tolerance changes with the final panel size. Check the vertex counts in the `coastlines` table returned by `zsave(layout_report = TRUE)`. For adjacent formations, retain common contacts or simplify the whole coverage together with `zgeneralise()`.

The [simulated coast](https://ajsmit.github.io/zplot-pages/gallery/formations.html) shows how to combine patterned rock units with faults. Give the dip bearing in degrees clockwise from grid north. A line reversal then leaves the teeth or balls on the same geological block. Use `zline()` with one named river, ridge or submarine feature at a time. A label needs a continuous length of visible line with room for the text. Check the rows of type `path` in the label report after resizing the figure.

### Measured depths and structural observations

On the [Tybee Roads map](https://ajsmit.github.io/zplot-pages/gallery/tybee.html), numbers give individual soundings in metres below mean low water. Colour represents depths interpolated between survey lines. Supply a map and the observations separately.

```r
# Template. Supply a depth map and a table of soundings.
survey <- zsoundings(map, d$x, d$y, d$depth, "Mean low water", id = d$id)
plan <- zenlarge(survey, 210, 345)
plan$candidates
```

Compare recovered labels with losses elsewhere in the pair. Once you have chosen an area, supply its frame coordinates as `x` and `y` and set `approve = TRUE`. Check the final placement with `zsave(layout_report = TRUE)`. Its `soundings` table includes missing depths and records outside each panel. Use the maps for scientific illustration only.

The [simulated field survey](https://ajsmit.github.io/zplot-pages/gallery/field-section.html) uses a local north reference for the map and the section. For inclined bedding, the short tick points down dip. A strike of 30° under the right-hand rule gives a dip direction of 120°. Supply either bearing to `zsymbol()` and set `key = TRUE` for a matching key.

The [Machiasport section](https://ajsmit.github.io/zplot-pages/gallery/machiasport.html) uses reported vertical depths below the casing. The label beside each fracture gives the measured distance down the hole. The short line through each observation shows apparent dip in the section plane. You can compare true and apparent dip in the section’s `structures` table.

`zborehole()` calculates the path of an inclined borehole, and `zsection()` places its intervals on a section. For terrain analysis, the horizontal distances and the elevations must both be in metres. The viewshed is a simple calculation that uses the nearest grid cell along each line of sight. `zdrainage()` stops where it reaches flat ground or a depression.

![Field symbols, structural measurements and meteorological conventions](img/symbols.png)

The [symbol sheet](gallery/symbols.html) shows the available points and lines. The symbols for bedding, foliation and thrust faults are simplified versions based on the [FGDC 2006 geologic map standard](https://pubs.usgs.gov/tm/2006/11A02/), and the wind barbs follow the [National Weather Service examples](https://www.weather.gov/hfo/windbarbinfo). The symbols are drawn with R and have the same licence as the package. They are intended for scientific figures. For an operational chart, use the symbols, datum and checks that the responsible authority requires.

## Thermal events

![Daily temperature and heatwave intensity off Western Australia](img/thermal-events.png)

```r
data("sst_WA", package = "heatwaveR")
clim <- heatwaveR::ts2clm(sst_WA,
    climatologyPeriod = c("1982-01-01", "2011-12-31"))
events <- zevents(heatwaveR::detect_event(clim))
zfigure(zflame(events, as.Date(c("2010-11-01", "2011-05-01"))),
        zlolli(events, metric = "intensity_max"))
```

**zplot** draws events that were detected elsewhere. Use **heatwaveR** or **heatwave3** for the detection, and supply the event table and the daily temperatures of one location to `zevents()`. If your daily data already include event numbers and intensities, use `zevents(daily = daily)`. Set `cold = TRUE` for cold spells. An event may begin before or end after the dates that you selected, and you will need the complete event table to obtain its full duration. The position where the temperature crosses the threshold is interpolated between two valid days. A missing day interrupts the line and the shading.

`zevent_view()` shows the map, the timeline and the daily temperatures of one event in a single figure. You select the event by its site, depth and number. The right column of the [Western Australian example](gallery/linked-scientific.html) shows what you will see when there are no observations in the selected dates.

![Peak date and daily temperature for a selected event off Western Australia](img/linked-scientific.png)

## Prepared measurements and statistical figures

![Spectrum, vector phase, correlations and a ternary plot](img/special.png)

`zspectrum()` needs observations at regular intervals. Supply the interval and its unit, and the frequencies will be in cycles per unit of time. `zpolar(east = u, north = v)` measures directions clockwise from north and omits calm observations. `zcorrelation()` calculates coefficients between columns of observations and records the pair counts in `$pairs`. Plot prepared coefficients directly with `zplot(r, limits = c(-1, 1), cmap = "anomaly")`. To examine a linear model, try `zdiagnostics(lm(dist ~ speed, data = cars))`.

![Site scores, abundance scores and plant composition in dune meadows](img/dunes.png)

Prepare ecological measurements in your analysis software. Draw the prepared matrix with `zplot()`. Preserve observed zeros and use `NA` for unsurveyed cells. Use `zmissing()` to mark gaps and `zstipple()` to show a supplied detection mask. For an existing ordination, `zordination()` displays the fitted scores with equal scales on both axes.

`zternary()` draws three fractions or percentages, in the order left, right and top. If you have counts, set `normalise = TRUE`. Rows that cannot be drawn are recorded in the result. `ztree()` needs a rooted tree with names and branch lengths.

`zdistribution()` draws histograms, bars, density curves, boxplots, violins, cumulative distributions and half-eye plots, and it also returns the summary values behind each figure. If you have calculated the intervals yourself, use `zribbon()`. For the members of an ensemble, `zensemble()` calculates weighted quantiles. When there are too many points to distinguish, `zreduce(x, y)` counts observations in rectangles and `zreduce(x, y, hex = TRUE)` counts observations in hexagons, and `zdense()` saves them as an image while the labels remain editable.

The remaining functions adjust a figure. Add observations and intervals with `zmark()`, change the limits of the axes with `zaxes()`, and change the wording with `zlabels()`. `zgroups()` sets the colour of each group. `zfigure(..., guide = TRUE)` combines matching group legends and `zlink()` gives panels the same range. To align a latitude–time field and a station record, use `zfigure(field, record, ncol = 1) |> zlink("x")`. Both panels must use the same time dimension, axis title and scale. For a complicated layout, `zlayout()` accepts figures within figures, unequal widths and empty positions, and `zinset()` adds a small locator map. If you want to edit a small field in an SVG file, use `zeditable()` before saving, and add a `description` for people who use a screen reader.

Every figure in the [gallery](gallery/index.html) has its own R script. You will need **heatwaveR** for the heatwaves and **vegan** for the dune meadows, as well as the optional packages for maps and graphics.

## Which functions will stay the same

The [function index](data/functions.csv) lists the purpose and stability tier of each exported function. Write long-lived scripts with the core functions where you can.

| Tier | Functions | What may change |
| --- | --- | --- |
| Core | 37 | An argument or result changes only with a named replacement. The earlier form keeps working, with a warning, for at least one minor release. |
| Specialist | 80 | A change appears in the package NEWS file and in the table of earlier forms below. |
| Experimental | 19 | A change appears in NEWS. The function may be renamed or removed. |

A superseded function keeps its tier until removal. During the warning period, calls still work and identify the replacement. The current pre-release consolidation removes redundant functions immediately. Update calls marked **Removed** in the [migration table](#updating-development-scripts).

The companion package **zplot3d** is experimental until version 0.1.0. A correction to a wrong scientific result takes effect immediately in every tier, and NEWS describes the difference.

## Moving scripts to version 2.0

Most scripts written for versions 1.0 to 1.5 run without a change. The table below lists every earlier form with a newer equivalent. Where both work, you may keep the earlier form. Version 2.0.0 removes one argument, namely `from` in `zvectors()`, because the same setting reversed velocity components and left bearings unchanged.

Four corrections change the appearance of some maps. A projected grid now has equal units on both axes, so a kilometre east is as long as a kilometre north. A map keeps the correct shape when you change the limits with `zaxes()`. Scale bars and north arrows without a stated location no longer appear on maps where the scale or the direction of north varies widely.

Version 2.0.0 makes two further corrections to existing figures. Contours now pass exactly through data values that equal the level, and a tree without units fills the panel.

## Updating development scripts

Choose the operation by the values you have and the quantity you want to show. A change of storage format alone calls for the same plotting function. An estimate at an unsampled station needs a separate decision about interpolation.

| Starting point | Operation | Result |
|---|---|---|
| Matrix, raster or array selection | `zplot()` | Supplied values at their original coordinates |
| Gridded field for a map | `zmap()` | Projected view of the same field |
| Curved cell boundaries or connected triangles | `zmesh()` | Values on the supplied geometry |
| Scattered samples and bin boundaries | `zreduce()` | Summary and count in each bin, with empty bins identified |
| Scattered samples and target coordinates | `zgrid()` | Estimates at target locations within the chosen range of influence |
| An existing field and a new grid | `zregrid()` | Values transferred to the new cells |

Supply a prepared rate or score directly. Keep survey effort, detection rules and ecological calculations in the analysis that produced the measurements.

The Since column names a release. Changes dated 2.2.0 are already present in the development versions numbered 2.1.0.9xxx, and 2.2.0 is the release in which those development versions appear.

| Earlier form | Current form | Since | Status | Note |
|---|---|---|---|---|
| `zpanels(a, "time", dates)` | `zplot(a, panels_at = list(time = dates))` | 1.5.0 | Removed | The function was removed in 1.5.0. |
| `zfigure(zplot(...), zplot(...))` | `zplot(a, panels_at = ) for repeated selections` | 1.5.0 | Both work | Both calls remain. The figure keeps its panels in display order. |
| `zmark(p, 0, 0, "arrows", ...) over zordination(scores)` | `zordination(fit, variables = TRUE)` | 1.9.0 | Both work | A fitted object adds the percentages and the scaling. |
| `ztree(ape::as.phylo(hclust(d)))` | `ztree(hclust(d))` | 1.9.0 | Both work | A clustering now has an axis of merge heights. |
| `zsave(p, file, width = , height = )` | `zsave(p, file, width_mm = , height_mm = )` | 1.5.0 | Both work | Both names are in mm. Supplying both raises an error. |
| `zmark(size = , width = )` | `zmark(size_mm = , width_mm = )` | 1.5.0 | Works with a warning | Use size in points for text. Since 2.2.0, size for a symbol gives a warning. |
| `zplot(data, limits = , contours = , ...)` | `zplot(data, scales = list(limits = ), appearance = list(contours = ))` | 1.5.0 | Both work | Direct options and grouped settings give the same panel. |
| `zvectors(u = , v = , from = TRUE)` | `zvectors(u = -u, v = -v)` | 2.0.0 | Removed | Version 1.9 gave a warning before the removal in 2.0.0. |
| `zvectors(speed = , bearing = , from = TRUE)` | `zvectors(speed = , bearing = , bearing_type = "to")` | 2.0.0 | Removed | The old argument had no effect on bearings. For reported wind origins use bearing_type = "from", which reverses these arrows. |
| `zfacet(...)$items` | `zplot(..., layout = "panels")$panels` | 1.6.0 | Removed | The result is a zfigure. |
| `readRDS(old_file)` | `zupgrade(readRDS(old_file))` | 1.6.0 | Both work | Saved panels from 1.0 onwards can be drawn. zupgrade() adds the current description. |
| `figure$panels[[2]]` | `ztarget(figure, "2") and zdescribe(figure)` | 1.8.0 | Both work | Paths also reach views within nested layouts. |
| `zplot(projected_grid) stretched to the panel` | `zplot(projected_grid) with equal grid units` | 1.9.0 | New result | Use zaxes(p, fixed = FALSE) for the earlier shape. |
| `zaxes(map, x = , y = ) released the map scale` | `zaxes(map, x = , y = ) keeps the map scale` | 1.9.0 | New result | The latitude correction follows the crop. |
| `zcartography(world, scale_km = )` | `zcartography(world, scale_km = , at = c(lon, lat))` | 1.9.0 | New result | A scale bar without a location is omitted where the scale varies by more than 25 percent. |
| `zcartography(polar, north = "true")` | `zcartography(polar, north = "true", at = c(lon, lat))` | 1.9.0 | New result | An arrow without a location is omitted where true north turns by more than 30 degrees. |
| `zfigure(kelvin, celsius, assume_same_units = TRUE)` | `zfigure(zconvert(kelvin, "degC", f), celsius, share = TRUE)` | 1.8.0 | Both work | Assume equal units only where the metadata are missing. |
| `zmark(lty = )` | `zmark(linetype = )` | 2.2.0 | Works with a warning | The name matches zlayer() and zgroups(). |
| `zgroups(lines = , guide = )` | `zgroups(linetype = , key = )` | 2.2.0 | Works with a warning | The names match zmark() and the key argument of other functions. |
| `zisolines(line = , width = , index_width = )` | `zisolines(linetype = , width_mm = , index_width_mm = )` | 2.2.0 | Works with a warning | The earlier widths are in points of 1/96 inch. |
| `zplot(contour_width = , index_width = )` | `zplot(contour_width_mm = , index_width_mm = )` | 2.2.0 | Works with a warning | Use width_mm and index_width_mm in zisolines(). The earlier widths are in points of 1/96 inch. |
| `ztexture("hatch", size_mm = )` | `ztexture("hatch", width_mm = )` | 2.2.0 | Works with a warning | size_mm gives the diameter of dots. |
| `zdense(size = )` | `zdense(size_mm = )` | 2.2.0 | Works with a warning | Symbol diameters are in mm. |
| `zsymbol(size = )` | `zsymbol(size_mm = )` | 2.2.0 | Works with a warning | Symbol diameters are in mm. |
| `zplot(a, panels_at = list(time = dates))` | `zplot(a, at = list(time = as.list(dates)))` | 2.2.0 | Works with a warning | A list or three or more values in at are compared. A vector of two values remains a range. |
| `zplot(a, panels_index = list(time = c(3, 1)))` | `zplot(a, index = list(time = c(3, 1)))` | 2.2.0 | Works with a warning | Two or more positions in index are compared. |
| `zfacet(d, x, y, by)` | `zplot(d, x, y, group = by, layout = "panels", inner = TRUE)` | 2.2.0 | Removed | share replaces scales. inner defaults to FALSE in zplot(). |
| `zfacet(d, x, y, by, group, collect = TRUE)` | `zplot(d, x, y, group = c(by, group), layout = "panels", inner = TRUE)` | 2.2.0 | Removed | For a two-way layout supply rows and columns in a named layout list. |
| `zmark(offset = )` | `zmark(offset_mm = )` | 2.2.0 | Works with a warning | The name states the unit, as in znames(). |
| `zmark(mark = , offset = , width = , lty = )` | `zmark(mark = , offset_mm = , width_mm = , linetype = )` | 2.2.0 | Works with a warning | An edit of a mark takes the argument names of zmark(). |
| `zmark(mark = , size = )` | `zmark(mark = , size_mm = )` | 2.2.0 | Works with a warning | For a symbol or an arrowhead. size remains the text size in points. |
| `zaction(s, "contours", width = )` | `zaction(s, "contours", width_mm = )` | 2.2.0 | Works with a warning | The earlier width is in points of 1/96 inch. |
| `zsave(p, file, page = )` | `zsave(p, file, format = )` | 2.2.0 | Works with a warning | format takes a specification from zformat(). |
| `zline(width = , spacing = )` | `zline(width_mm = , spacing_mm = )` | 2.2.0 | Works with a warning | Both lengths are in mm and must be positive. |
| `zisolines(index = )` | `zisolines(index_contours = )` | 2.2.0 | Works with a warning | The name matches index_contours in zplot(). index selects positions in zplot(). |
| `zdepth_bands(index = )` | `zdepth_bands(index_contours = )` | 2.2.0 | Works with a warning | The name matches index_contours in zplot() and zisolines(). |
| `zpage(paper, span = )` | `zformat(paper, span = )` | 2.2.0 | Removed | Both calls return the same specification for A4, Letter and A3 paper. For a slide, zpage() keeps two columns and zformat() uses one. |
| `zplate(paper = )` | `zplate(background = )` | 2.2.0 | Works with a warning | background is the page colour. paper is the sheet format, as in zformat(). |
| `zgis(r)` | `zplot(r)` | 2.2.0 | Removed | Pass a raster object or path. Select a layer by name or index. |
| `zdaily(daily)` | `zevents(daily = daily)` | 2.2.0 | Removed | Supply the event numbers and intensities from the source. |
| `zpolygon_hatch(globe, area, "Survey")` | `zhatch(globe, area, "Survey")` | 2.2.0 | Removed | Supply sf polygons with a known CRS. Use colour = "#193648" for the earlier ink. |
| `zmosaic(a, b)` | `zlayout(a, b)` | 2.2.0 | Removed | Views supplied in order keep their headings and keys. |
| `zbins(x, y)` | `zreduce(x, y, hex = TRUE)` | 2.2.0 | Removed | Rectangles use observed ranges or explicit edges. |
| `zphase(u, v)` | `zpolar(east = u, north = v)` | 2.2.0 | Removed | Name both components to obtain compass bearings. |
| `znorm(p, method)` | `zscale(p, method = method)` | 2.2.0 | Removed | Name the transformation and any parameter. |
| `zplot(data, title = )` | `zlabels(p, title = )` | 2.2.0 | Works with a warning | Set titles, subtitles, captions, source credits, axis and key wording after plotting. |
| `zplot(data, units = )` | `zplot(zdeclare(data, units = ))` | 2.2.0 | Works with a warning | Supply missing units on the observations. Use zconvert() to change values to another unit. |
| `zsurface()` | `zplot3d::zsurface()` | 2.2.0 | Removed | The function moved to the companion package zplot3d. Load zplot3d before the script runs. |
| `zvolume()` | `zplot3d::zvolume()` | 2.2.0 | Removed | The function moved to the companion package zplot3d. |
| `zobjects()` | `zplot3d::zobjects()` | 2.2.0 | Removed | The function moved to the companion package zplot3d. |
| `zcamera()` | `zplot3d::zcamera()` | 2.2.0 | Removed | The function moved to the companion package zplot3d. |
| `zpick()` | `zplot3d::zpick()` | 2.2.0 | Removed | The function moved to the companion package zplot3d. |
| `zalign(reference, field)` | `zalign(plot, reference)` | 2.2.0 | New result | The first field is now returned on the grid of the second. A message states the order once per session. |
| `zalign(reference = , field = )` | `zalign(plot = , reference = )` | 2.2.0 | Works with a warning | The field to align has the name plot in every function. |
| `zenlarge(width = , height = )` | `zenlarge(width_mm = , height_mm = )` | 2.2.0 | Works with a warning | Both names are in mm. |
| `zanimate(width = , height = )` | `zanimate(width_mm = , height_mm = )` | 2.2.0 | Works with a warning | Both names are in mm. |
| `zsheet(box = )` | `zsheet(box_mm = )` | 2.2.0 | Works with a warning | The values are in mm. The box of zinset() is in fractions of the panel. |
| `zedit(p, title = )` | `zlabels(p, title = )` | 2.2.0 | Removed | Use zaxes() for ticks, zscale() for colours and zisolines() for contours. |
| `zabundance(counts, effort)` | `zplot(rates)` | 2.2.0 | Removed | Prepare rates outside zplot. Retain missing cells and observed zeros. |
| `zstairs(edges, y)` | `zplot(edges, y, type = "step")` | 2.2.0 | Removed | Give one more edge than interval values. |
| `zcurve(p, f)` | `zreference(p, fun = f)` | 2.2.0 | Removed | Supply the function by name. |
| `zguide(a, b)` | `zfigure(a, b, guide = TRUE)` | 2.2.0 | Removed | Use guide = c(1, 3) to select panels. |
| `zempirical(x)` | `zdistribution(x, "empirical")` | 2.2.0 | Removed | Name weights and group. Use colour for group colours. |
| `zhalfeye(x)` | `zdistribution(x, "halfeye")` | 2.2.0 | Removed | Supply one unweighted sample. |
| `zplot_appearance(...)` | `appearance = list(...)` | 2.2.0 | Removed | Supply the settings directly or reuse a named list. |
| `zplot_scales(...)` | `scales = list(...)` | 2.2.0 | Removed | Supply the settings directly or reuse a named list. |
| `zplot_annotations(...)` | `zlabels(...)` | 2.2.0 | Removed | Supply the wording after plotting. |
| `zplot_layout(...)` | `layout = list(...)` | 2.2.0 | Removed | Supply the settings directly or reuse a named list. |
| `zplot_sampling(...)` | `sampling = list(...)` | 2.2.0 | Removed | Supply the settings directly or reuse a named list. |

The same table is installed with the package, with one runnable example per row. Open it with `read.csv(system.file("policy", "migration.csv", package = "zplot"))`. Figures saved by an earlier version can still be drawn. Apply `zupgrade()` to a copy before you edit the figure, and keep the original file.

## Control map detail at print size

Use [the Hawaiʻi depth grid](https://ajsmit.github.io/zplot-pages/gallery/seabed.html) to compare the same map on two sheets. The colour key stays fixed when the smaller sheet omits intermediate isobaths. The light bearings affect the shading alone.

```r
# Template. Supply a grid of depths in metres.
map <- zplot(depth, aspect = "equal") |>
  zdepth_bands(c(250, 750, 1500, 2500, 3500, 4500, 5250),
               datum = "EGM2008", positive = "down",
               contours = seq(500, 5500, 500), index = seq(1000, 5000, 1000)) |>
  zrelief(shade = "tint", azimuth = c(265, 305, 345), minor_max_scale = 1200000)
```

On a geological map, simplify the complete coverage before colouring individual units. The [Willow valley workshop](https://ajsmit.github.io/zplot-pages/gallery/folds.html) shows how to protect a reference site and repeat a name along a river.
