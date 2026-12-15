# Why zplot?

A day in the ocean can be a map. Fix a longitude instead of a date and the same observations describe a section through time. Pick a station and you have a time series. At the intersection of all three views, the temperature should agree down to the last stored digit.

That's the design principle behind zplot. Keep the measurements in their original dimensions for as long as possible. Make the selection visible in R, then put the panels together at the width you intend to publish.

![An OSTIA map and the corresponding section along a meridian](img/t07.png)

[Reproduce the comparison in lesson 7](tutorials/t07.html)

## Who uses the same approach?

An oceanographer might check whether a temperature front crosses a survey route. An atmospheric scientist might ask how many ensemble members predict a positive anomaly. The relevant sample size can vary from cell to cell. A geologist needs to know whether interpolation crossed a mapped fault, while an ecologist needs to distinguish an unsurveyed site from a quadrat where a species was absent.

Each question involves a choice about what to count, where to interpolate or which units belong together. In zplot you can inspect the selected coordinates and the numerical field before exporting. You can still supply a data frame when each row represents a plant, a station or an event.

## Choosing a plotting system

The same map can be drawn in several systems. The practical difference is where you make each decision.

| Task | ggplot2 | Matplotlib | zplot |
| --- | --- | --- | --- |
| Draw a gridded field | Map columns to position and fill with [geom_raster or geom_tile](https://ggplot2.tidyverse.org/reference/geom_tile.html). | Give [pcolormesh](https://matplotlib.org/stable/api/_as_gen/matplotlib.axes.Axes.pcolormesh.html) a matrix and its grid. | Supply an array or select a slice by variable and coordinate directly from NetCDF or Zarr. |
| Compare measurements | [Aesthetic mappings](https://ggplot2.tidyverse.org/reference/ggplot.html) and grouped layers suit tables of observations. | Add artists to explicit axes and control each colour normalisation. | Use a single panel object per selection. Request a shared key for comparable fields and check the units. |
| Draw a projected map | Use [coord_sf](https://ggplot2.tidyverse.org/reference/ggsf.html) with spatial layers. | With Cartopy, distinguish the [source transform and target projection](https://cartopy.readthedocs.io/stable/tutorials/understanding_transform.html). | Specify the display projection in zmap and the source coordinate system for each added layer. |
| Lay out a paper figure | Use facets for repeated groups or a composition package for separate plots. | Arrange [subplots](https://matplotlib.org/stable/api/_as_gen/matplotlib.pyplot.subplots.html) and colour bars in a figure. | Combine panels with zfigure or name rectangular spans in zlayout. Set the final width and height in millimetres. |

If your analysis already produces a tidy table and relies on an extension geom, ggplot2 can be the most direct route. Matplotlib already accepts arrays, and Python users can combine xarray, Cartopy and Matplotlib to work with labelled data. The reason to choose zplot is the combination of array selection and scientific figure conventions in one R interface.

### A small comparison you can check

The first expression uses the elevation matrix directly. For the ggplot2 version, build the corresponding cell table in column-major order. Both drawings put the first stored row at the bottom. [Lesson 1](tutorials/t01.html) shows the change required for a north-up map of this hill.

```r
h <- datasets::volcano
zplot::zplot(h, aspect = "equal", label = "Elevation (m)")

cells <- expand.grid(row = seq_len(nrow(h)), column = seq_len(ncol(h)))
cells$height <- as.vector(h)
stopifnot(cells$height[2] == h[2, 1])
ggplot2::ggplot(cells, ggplot2::aes(column, row, fill = height)) +
  ggplot2::geom_raster() + ggplot2::coord_fixed()
```

The cell table adds two coordinate columns. With long time series or many depths, selecting the plane before creating a plot also avoids loading observations you won't display. No performance ranking follows from this small comparison.

## From storage to the printed page

**Select a window.** The R code resolves dimension names, coordinates, units and the requested indices. A NetCDF file can be read in blocks. A delayed rzarr object supplies the selected values. The default panel limit is 20 million cells. Smaller reads reduce temporary allocations, but you still need space for the selected matrix and the output image.

**Decide what a cell means.** Supplied cell bounds determine the footprint. Without bounds, interior edges lie halfway between centres. Bilinear display interpolation estimates a value before assigning a colour. Regridding changes the grid used for later calculations. A mean over an area, a total and a category require different methods. Compare [two neighbourhood estimates](examples/e006.html) and [area means](examples/e008.html).

**Draw at the intended scale.** Rcpp connects R to the C++ routines that assign raster pixels and resolve the visible surface in three dimensions. Grid provides the page layout and annotations. A PDF can combine a raster field with vector lettering and lines. Check narrow features at the exported resolution, particularly if a contour follows a front only a few cells wide.

**Respect the coordinates.** For a local longitude–latitude view, the automatic aspect uses the cosine of the middle latitude. A projected map preserves equal scales in projected coordinates. The length on the ground can still vary across the page. Compare the [Atlantic distance circles](atlas/m08.html) before choosing a projection for a regional study.

## Installation

The website and example scripts are public. The zplot package repository remains private. With repository access and a working R development toolchain, install the tagged version as follows.

```r
install.packages(c("remotes", "Rcpp"))
remotes::install_github("ajsmit/zplot", ref = "v1.0.0", upgrade = "never")
library(zplot)
stopifnot(packageVersion("zplot") == "1.0.0")
```

If you have the source archive, run `R CMD INSTALL zplot_1.0.0.tar.gz` in a terminal. Install only the optional packages needed for your examples. The following selection covers the atlas and most exercises.

```r
install.packages(c("ragg", "png", "ncdf4", "sf", "maps", "digest",
                   "geosphere", "isoband", "geometry", "vegan", "ape"))
```

Lessons 6, 7 and 15 use the example datasets in [rzarr](https://ajsmit.github.io/rzarr-pages/). The tutorials and worked examples were tested with rzarr 3.1.2. Some older gallery scripts use additional packages, including heatwave3, heatwaveR, terra and rnaturalearthhires. See the [package guide](guide.html) for individual requirements.

## Sources

The [map atlas](atlas/index.html) uses [NOAA ERSST v5](https://psl.noaa.gov/data/gridded/data.noaa.ersst.v5.html) and [NCEP/NCAR Reanalysis 1](https://psl.noaa.gov/data/gridded/data.ncep.reanalysis.derived.pressure.html) from NOAA Physical Sciences Laboratory, Boulder, Colorado, USA. The analyses use monthly climatologies for 1991–2020. The map scripts specify the sampled months and verify the downloaded data files. The earthquake sample comes from the R datasets package, `quakes`. The [Natural Earth](https://www.naturalearthdata.com/) layers include generalised SRTM Plus bathymetry. City coordinates used for orientation are approximate.

The teaching examples use datasets supplied with R, the vegan dune meadow data and simulations identified in the respective scripts. The ocean examples use UK Met Office OSTIA sea surface temperatures and NOAA GODAS potential temperatures distributed with rzarr. Original gallery data sources include the [AVISO+ eddy atlas](https://doi.org/10.24400/527896/a01-2026.001) and the [Köppen–Geiger climate maps](https://doi.org/10.1038/s41597-023-02549-6). The [urban occurrence example](gallery/occurrence.html) describes the aggregation of the IUCN raster.

The course follows the teaching approach of [Tangled Bank](https://tangledbank.netlify.app/) and the [rzarr tutorials](https://ajsmit.github.io/rzarr-pages/tutorials/). Each chapter begins with a scientific question and includes a calculation you can check independently.

### Review status

The 1.0.0 package checks passed on macOS, Linux and Windows with rzarr 3.1.2. Numerical comparisons and on-screen visual checks support this version. The atlas comprises digital designs prepared with AI assistance. Independent figure reproduction by scientists in the four disciplines remains scheduled for version 1.0.1. We have deferred the review of printed maps by practising cartographers.
