# zplot for scientific figures

zplot draws scientific figures from labelled arrays and observations. Select a place, time or depth once, then use its coordinates and units to compare maps, sections, profiles and time series. Specify separately how the measurements appear on the page.

[Open the website](https://ajsmit.github.io/zplot-pages/) · [Course](https://ajsmit.github.io/zplot-pages/tutorials/) · [Examples](https://ajsmit.github.io/zplot-pages/examples/) · [Atlas](https://ajsmit.github.io/zplot-pages/atlas/)

This repository contains the public documentation for zplot 2.1.0.9038 and three [worked examples](https://ajsmit.github.io/zplot-pages/strokes.html#latex-maths) for mathematical labels, patterned fills and lines that end at symbol outlines. The [stroke comparison](https://ajsmit.github.io/zplot-pages/gallery/stroke-profiles.html) shows the same time series and map under all three profiles. Read the [design notes](source/design.md) to learn about the plotting approach, how to obtain the package and where the data come from. The source code of the R package is in a separate private repository.

## Rebuild the site

You need Python 3.10 or later and Pandoc 3.8 or later. Run these commands from the root of the repository. The images, reference pages and scripts are already included, so you do not need R to build the website.

```sh
python3 source/build.py
python3 source/check.py
```

The second command checks the links between pages, the number of images, that no two figures are the same, and the contents of the four script archives.

## Regenerate Lesson 3

The [additional comparisons](https://ajsmit.github.io/zplot-pages/tutorials/t03.html#comparisons) use zplot 2.1.0.9038 linked in the lesson. Install **rzarr**, **sf** and **maps** for the coastal examples. After preparing the scripts, run `bash source/run.sh code/t03.R`. Check that R writes the main figure and all 14 additional figures. With version 1.0.0 the script draws the original figure and skips the extra comparisons.

## Revise the worked examples

Edit the lessons in `source/lessons.json` or the R examples in `source/*.Rmd`. Most of the lesson text is Markdown, but the title, headings, first paragraph and caption are plain text. In the example files a heading that begins with a plus sign defines a shared block of R code. A line beginning with an at sign inserts the corresponding block in a standalone script. Rebuild the scripts before regenerating the figures.

```sh
python3 source/prepare.py
Rscript source/format.R
bash source/run.sh code/e[0-9]*.R code/t[0-9]*.R code/m[0-9]*.R
bash source/posters.sh
python3 source/build.py
python3 source/check.py
```

The Atlas and Examples use separate R renders for the full figure and the thumbnail. Set the page dimensions in `source/prepare.py` and the preview dimensions in `source/thumb.R`. Smaller physical pages increase the size of the lettering relative to the figure. The higher raster resolution preserves fine lines. The preview omits page headings and captions where the card already supplies the context. All full figures retain their original data and map projections.

The optional formatting step uses styler and preserves the original code when the expressions differ. The figure scripts use zplot, optional R packages and public data files. The atlas stores downloaded files in the zplot cache. Set `ZPLOT_CACHE` to use another directory. The poster script uses pdfjam to place each publication PDF on a landscape A2 sheet.

Every figure in the gallery has one R script in `code/`, with the same name as the figure. Edit these scripts directly, and add the name, title and description of a new figure to `source/gallery.json`. Then run `bash source/run.sh code/NAME.R` to make the figure. The eddy script needs two files that `code/eddy_tracks.py` extracts from the AVISO+ atlas.

The guide and function reference use the release revision recorded in `source/package.json`. Install that revision before refreshing the exported names and rendering figures. For an untagged development version, run `python3 source/release.py --commit` with the matching GitHub installation and package checkout at `../zplot`. To refresh the guide and reference at the same revision, run `python3 source/import.py`. The import replaces `source/guide.md` with text from the package GUIDE.md and source/start.md, so edit the relevant source. Keep source data, manuscript material and private package archives outside the public checkout.

The import runs the Reference examples with **zplot**, **evaluate** and **ragg**. The scripts in `source/inputs` supply example data or adapt a call for the website. The elevation example downloads terrain tiles on the first run. The PDF previews require Poppler’s `pdftoppm`. The code, printed results and figures go to `source/worked` and `img/reference`. To repeat the examples alone, run `Rscript --vanilla source/worked.R`, then `python3 source/build.py` and `python3 source/check.py`.

Inspect all rendered figures and verify data attribution before publishing changes. Independent scientific reproduction and the professional print review remain deferred.

## Publish a matching website

Install the tagged package in the R library used by `Rscript --vanilla`. Set
`ZPLOT_EDDIES` to the directory containing `cyclonic.csv.gz` and
`anticyclonic.csv.gz`, then run `bash source/render.sh` from the website root.
The script checks the installed version against the package checkout, refreshes
the guide and help pages, and runs the examples, tutorials, gallery and atlas.
Check the proofs before publishing. Tag the website with the same version as
the package so that an older installation has a matching set of examples.

The Hawaiʻi gallery scripts use the prepared [depth and geological data](data/hawaii-maps.zip). To rebuild the data from NOAA and USGS sources, run [hawaii-build.R](data/hawaii-build.R) in an empty directory. The site build uses Poppler (`pdftotext` and `pdftoppm`) to check the grid spacing in the A3 PDFs and render both enlarged details.
