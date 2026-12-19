# Why zplot?

Suppose that we have a year of ocean temperatures on a grid. If we select one day, we have a map. If we select one longitude, we have a section of latitude against time, and if we select one station, we have a time series. All three come from the same observations, and they must show the same temperature wherever they share a place and a date.

**zplot** is designed around this idea. The measurements remain in an array with their coordinates and units, and we choose which part of the array to draw. The selection is written in the R script, so you (and anybody who reviews your work) can check which values were used.

![An OSTIA map and the corresponding section along a meridian](img/t07.png)

[Reproduce the comparison in lesson 7](tutorials/t07.html)

## What a figure preserves

In a temperature map and a station record, the same cell on the same date should have the same value. Passing the selected record directly to a map mark preserves its location. Changing the scale on an axis changes the spacing of the values. Changing a text displacement changes the distance on paper. These operations answer different questions and require different units.

A comparison also depends on what is held fixed. If identical temperatures are drawn first as native cells and then with bilinear interpolation, the front can appear to change between frames. The book development version checks that the interpolation method stays fixed. In the book development version (2.1.0.9022), the observations in a line movie can change while both axis limits stay fixed. Minor tick positions retain their original measurement units across a change of scale. The labelled ruler and the hand-traced maze illustrate the limits of this approach. Grid can combine physical and data coordinates within a custom drawing. Recording mouse events additionally requires an application that defines how new observations are acquired.

## Why do the tick and label sit there?

In the Navy style, the bottom and left major ticks extend 1.15 mm beyond the frame on paper. Their labels start 1.3 mm from the frame. That leaves 0.15 mm between the tick endpoint and the measured text box. Choosing an explicit inward or outward direction gives a different construction. A physical dimension requires a reference point as well as a number.

The same distinction applies to a mosaic. A cell includes its axes and headings. Its data frame can start further to the right when the vertical axis has longer labels. The layout chapter of the zplot book measures both positions on a PDF device. Sections 22 to 30 of the package design policy give the reasons, exceptions and regression checks for these and related drawing decisions.

## Who uses the same approach?

Scientists in many fields work with measurements on grids. An oceanographer may want to know whether a temperature front crosses a survey route. An atmospheric scientist may count how many ensemble members predict a positive anomaly, and must allow for missing members. Geologists need to know whether an interpolation crossed a fault, and ecologists need to distinguish a site that was never surveyed from a quadrat in which a species was absent.

In each of these examples we must decide what to count, where to interpolate, or which units belong together. With **zplot** you can inspect the selected coordinates and values before you save the figure. You can also supply an ordinary data frame in which each row represents a plant, a station or an event.

## Choosing a plotting system

You can draw the same map in **ggplot2**, Matplotlib or **zplot**. The table shows how the same four tasks are done in each package.

| Task | ggplot2 | Matplotlib | zplot |
| --- | --- | --- | --- |
| Draw a gridded field | Map columns to position and fill with [geom_raster or geom_tile](https://ggplot2.tidyverse.org/reference/geom_tile.html). | Give [pcolormesh](https://matplotlib.org/stable/api/_as_gen/matplotlib.axes.Axes.pcolormesh.html) a matrix and its grid. | Supply an array or select a slice by variable and coordinate directly from NetCDF or Zarr. |
| Compare measurements | [Aesthetic mappings](https://ggplot2.tidyverse.org/reference/ggplot.html) and grouped layers suit tables of observations. | Add artists to explicit axes and control each colour normalisation. | Use a single panel object per selection. Request a shared key for comparable fields and check the units. |
| Draw a projected map | Use [coord_sf](https://ggplot2.tidyverse.org/reference/ggsf.html) with spatial layers. | With Cartopy, distinguish the [source transform and target projection](https://cartopy.readthedocs.io/stable/tutorials/understanding_transform.html). | Specify the display projection in zmap and the source coordinate system for each added layer. |
| Lay out a paper figure | Use facets for repeated groups or a composition package for separate plots. | Arrange [subplots](https://matplotlib.org/stable/api/_as_gen/matplotlib.pyplot.subplots.html) and colour bars in a figure. | Combine panels with zfigure or name rectangular spans in zlayout. Set the final width and height in millimetres. |

Which one should you use? If your data are already in a tidy table, or you need one of the many **ggplot2** extensions, then **ggplot2** is usually the best choice. If you work in Python, Matplotlib accepts arrays directly and works well with xarray and Cartopy. I suggest **zplot** when you work in R and your data are arrays, and especially when you want to draw maps, sections and time series from the same file.

### A small comparison you can check

Let us draw `volcano` in both packages. With **zplot** we supply the matrix directly. For **ggplot2** we first make a table with one row for each cell, in the order in which R stores the matrix (column by column). Both figures have the first row of the matrix at the bottom. In [Lesson 1](tutorials/t01.html) you will see how to reverse the columns, because the first column of `volcano` is the eastern edge of the survey.

```r
h <- datasets::volcano
zplot::zplot(h, aspect = "equal", label = "Elevation (m)")

cells <- expand.grid(row = seq_len(nrow(h)), column = seq_len(ncol(h)))
cells$height <- as.vector(h)
stopifnot(cells$height[2] == h[2, 1])
ggplot2::ggplot(cells, ggplot2::aes(column, row, fill = height)) +
  ggplot2::geom_raster() + ggplot2::coord_fixed()
```

The table needs two additional columns for the coordinates. This is no problem for a small matrix. For a long time series or many depths, it is better to select what we need before drawing, so that R does not have to load observations that we will not use. This small example tells us nothing about which package is faster.

## From storage to the printed page

**Select the data.** **zplot** uses the names of the dimensions, their coordinates and your selection to decide which values to read. It can read a NetCDF file in blocks, and a delayed **rzarr** object supplies only the selected values. By default a panel can have up to 20 million cells. The selected matrix and the finished image must both fit in the memory of your computer.

**Decide what a cell means.** **zplot** uses the cell boundaries in the file. If there are none, the boundaries are placed halfway between neighbouring centres. Two kinds of interpolation are available, and they have different purposes. Bilinear display interpolation only changes the colours between the centres, whereas regridding makes a new grid for later calculations. The correct method also depends on the variable, because a mean over an area, a total and a category must be treated differently. Compare [two neighbourhood estimates](examples/e006.html) and [area means](examples/e008.html).

**Draw the figure at its final size.** The calculations that assign a colour to every pixel are written in C++, which R uses through **Rcpp**. The **grid** package draws the axes, labels and legends. In a PDF, the field is an image, while the text and lines remain sharp when enlarged. Always check narrow features at the final resolution, particularly where a contour follows a front that is only a few cells wide.

**Keep the shape of the map correct.** A degree of longitude becomes shorter towards the poles. For a regional map in longitude and latitude, **zplot** adjusts the width of the map with the cosine of the middle latitude. A projected map has equal scales along its two axes, but the distance on the ground may still vary across the page. Have a look at the [Atlantic distance circles](atlas/m08.html) before you choose a projection for your own region.

## Line widths on the page

The standard data line is 0.40 mm wide. Navy, Crimson and Graphite use a black line with coloured axes and ticks. Navy uses a 0.24 mm frame, 0.21 mm ticks and 0.14 mm dashed major grid lines on a time series. Using physical widths keeps the same hierarchy in a PDF and a raster export at the same page size. A short arrow keeps its tip at the specified endpoint. Its head becomes smaller when the space along the shaft is limited.

[Compare the three profiles](gallery/stroke-profiles.html) or [choose personal defaults](guide.html#stroke-weights-for-figures-and-maps).

## Installation

The site documents **zplot 2.1.0.9032**. The [stable examples](https://github.com/ajsmit/zplot-pages/tree/v2.1.0) and [stable package](https://github.com/ajsmit/zplot/releases/tag/v2.1.0) share a version tag. With access to the private package repository, run the following commands in a fresh R session to install the version used for the Reference examples.

```r
install.packages(c("remotes", "Rcpp"))
remotes::install_github("ajsmit/zplot", ref = "@revision", upgrade = "never")
library(zplot)
stopifnot(all(c("zformat", "zproof", "zoutput", "zstyles") %in% getNamespaceExports("zplot")),
          all(c("panels_at", "panels_index") %in% names(formals(zplot))))
```

The companion package **zplot3d** supplies the functions for surfaces, volumes and terrain scenes. For scripts with `library(zplot3d)`, install **zplot** first. With access to the companion repository, run `remotes::install_github("ajsmit/zplot3d", upgrade = "never")`. The [function reference](reference/index.html) covers **zplot**.

### Publication size

Choose a destination with [zformat()](reference/zformat.html). On A4 paper a single column measures 85 mm with the default margins. Two columns together measure 176 mm. The wider placement gives the data more room at the same type size. A slide uses larger type and heavier lines for viewing at a distance.

```r
options(zplot.format = zformat("A4"), zplot.style = "Navy")
p <- zplot(lynx, type = "line")
zproof(p, caption = "Figure 1. Annual lynx records.")
zsave(p, "lynx.pdf")
zsave(p, "lynx-slide.png", format = zformat("slide"))
zsave(p, "lynx-grey.pdf", output = zoutput(colour = "monochrome"))
```

Use [zproof()](reference/zproof.html) to compare the lettering with the surrounding text. [zstyles()](reference/zstyles.html) lists the twelve designs. [zoutput()](reference/zoutput.html) controls typography, colour reproduction and stroke weight. For regular Cartesian grids, zplot measures the space for labels and legends before adding a clear gap of 1.8 mm. Type size varies with panel width. The size of ordinary points depends on the number and distribution of observations. See the [station example](guide.html#publication-widths) for a one-column export.

Some illustrations retain the typography and spacing of earlier releases. Use `options(zplot.adaptive = FALSE)` for fixed sizes. The [tidal graph](gallery/latex-maths.html) requires **latex2exp**. The [kelp blade lengths](gallery/texture-fills.html) and [temperature curves](gallery/marker-joins.html) illustrate patterned fills and symbol outlines.

The other packages are optional, and you only need those that your example uses. The following packages are enough for the atlas and most of the exercises.

```r
install.packages(c("ragg", "png", "ncdf4", "sf", "maps", "digest",
                   "geosphere", "isoband", "geometry", "vegan", "ape"))
```

The [optional station comparisons in Lesson 3](tutorials/t03.html#comparisons) use **zplot** 2.1.0.9032. The ocean examples in Lesson 3 and the exercises in Lessons 6, 7 and 15 use the example datasets in [**rzarr**](https://ajsmit.github.io/rzarr-pages/). The tutorials and worked examples were tested on macOS with **rzarr** 3.1.2.9008. Some of the scripts in the gallery need additional packages, including **heatwaveR**, **terra**, **rnaturalearth** and **rnaturalearthhires**. The page of each figure lists the packages that the script loads.

## Sources

The [map atlas](atlas/index.html) uses [NOAA ERSST v5](https://psl.noaa.gov/data/gridded/data.noaa.ersst.v5.html) and [NCEP/NCAR Reanalysis 1](https://psl.noaa.gov/data/gridded/data.ncep.reanalysis.derived.pressure.html) from NOAA Physical Sciences Laboratory, Boulder, Colorado, USA. The analyses use monthly climatologies for 1991–2020. The map scripts specify the sampled months and verify the downloaded data files. The earthquake sample comes from the R datasets package, `quakes`. The [Natural Earth](https://www.naturalearthdata.com/) layers include generalised SRTM Plus bathymetry. City coordinates used for orientation are approximate.

The lessons and examples use datasets that come with R, the dune meadow data in **vegan**, and simulated data. Each script states when the data are simulated. The ocean examples use UK Met Office OSTIA sea surface temperatures and NOAA GODAS potential temperatures, which are included with **rzarr**. The original gallery also uses the [AVISO+ eddy atlas](https://doi.org/10.24400/527896/a01-2026.001) and the [Köppen–Geiger climate maps](https://doi.org/10.1038/s41597-023-02549-6). The page on [urban occurrence](gallery/occurrence.html) explains how the IUCN raster was summarised.

The course follows the teaching approach of BCB744 on [The Tangled Bank](https://tangledbank.netlify.app/) and of the [**rzarr** tutorials](https://ajsmit.github.io/rzarr-pages/tutorials/). Every lesson starts with a scientific question and includes a calculation with which you can check the result.

### Review status

We checked the [original tutorials, examples and atlas figures](https://github.com/ajsmit/zplot-pages/tree/v2.1.0.9020). The checks included numerical comparisons and inspection of digital proofs. The atlas maps were prepared with AI assistance. User studies, independent comparisons with other graphics systems, reproduction by scientists and the review of printed maps by practising cartographers remain deferred.
