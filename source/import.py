"""Collect the package guide and function reference from the adjacent release checkout."""
import csv,json,re,subprocess
from pathlib import Path
pkg=Path('../zplot')
# The site has one script per figure. Link the guide to the gallery pages.
LINKS=[
 ('(code/hatch-styles.md)','(img/hatch-styles.png)'),
 ('[temperature example](code/marker-joins.R)','[temperature example](gallery/marker-joins.html)'),
 ('[tidal example](code/latex-maths.R)','[tidal example](gallery/latex-maths.html)'),
 ('[kelp example](code/texture-fills.R)','[kelp example](gallery/texture-fills.html)'),
 ('[Bézier example](code/bezier-links.R)','[Bézier example](gallery/bezier-links.html)'),
 ('[oxygen example](code/math-labels.R)','[oxygen example](gallery/math-labels.html)'),
 ('[arrowhead comparison](code/arrow-shapes.R)','[arrowhead comparison](gallery/arrow-shapes.html)'),
 ('[acoustic telemetry script](code/connections.R)','[acoustic telemetry script](gallery/connections.html)'),
 ('[Iceland example](code/label-placement.R)','[Iceland example](gallery/label-placement.html)'),
 ('[Cape coast example](code/boundaries.R)','[Cape coast example](gallery/boundaries.html)'),
 ('The [current mapping lesson](vignettes/flow-coordinates.Rmd) shows','The current mapping lesson, `vignettes/flow-coordinates.Rmd` in the package source, shows'),
 ('[Cape Town script](code/cape-relief.R)','[Cape Town script](gallery/cape-relief.html)'),
 ('[R script for the orange trees](code/type-ticks.R)','[R script for the orange trees](gallery/type-ticks.html)'),
 ('[gallery script](code/strokes.R)','[gallery script](gallery/stroke-profiles.html)'),
 ('[gallery](code/gallery09.R)','[gallery](gallery/routes.html)'),
 ('[working example](code/explorer.R)','[working example](gallery/explorer.html)'),
 ('print(zstudio(example_session))','print(zstudio(session))'),
 ('install **rzarr**, **ncdf4**, **sf** and **ragg**, and run `source("code/linked-godas.R")`. This [GODAS example](code/linked-godas.R) makes the same selection from a NetCDF file and from delayed Zarr 2 and Zarr 3 arrays.','install **rzarr**, **ncdf4**, **sf** and **ragg**, and run `source("code/linked-godas.R")`. This [GODAS example](gallery/linked-godas.html) reads the temperatures from a NetCDF file.'),
 ('[global and southern African examples](code/land.R)','[global](gallery/climate.html) and [southern African](gallery/southern-africa.html) examples'),
 ('[ecosystem example](code/occurrence.R)','[ecosystem example](gallery/occurrence.html)'),
 ('Run [the OSTIA example](code/bands.R) to reproduce the two figures.','The scripts for the [bands](gallery/bands.html) and the [band masks](gallery/band-masks.html) reproduce the two figures.'),
 ('[OSTIA section](code/time.R)','[OSTIA section](gallery/time.html)'),
 ('[worked example](code/time.R)','[worked example](gallery/time.html)'),
 ('[OSTIA example](code/patterns.R)','[OSTIA example](gallery/patterns.html)'),
 ('The [map and contour examples](code/aspect.R) calculate','The [map](gallery/aspect.html) and [contour](gallery/contours.html) examples calculate'),
 ('[NOAA ERSST v5 example](code/projections.R)','[NOAA ERSST v5 example](gallery/projections.html)'),
 ('The [base map examples](code/earth.R) show how to add towns and choose your own colours. Run `Rscript code/earth.R output --download` once to download the files. After that, `Rscript code/earth.R output` works without an internet connection.','The examples for the [Agulhas Bank](gallery/agulhas-bank.html), [Lake Victoria](gallery/victoria.html) and [Fiji](gallery/fiji.html) show how to add towns and choose your own colours. The scripts download the Natural Earth files that they need.'),
 ('[survey and Australia script](code/layers.R)','scripts for the [survey](gallery/layers.html) and [Australia](gallery/frame.html)'),
 ('[eddy example](code/eddies.R)','[eddy example](gallery/eddies.html)'),
 ('[coastal example](code/coast.R)','[coastal example](gallery/coast.html)'),
 ('[**rzarr** example](code/regrid.R)','[**rzarr** example](gallery/regrid.html)'),
 ('[California example](code/coastal07.R)','[California example](gallery/coastal07.html)'),
 ('[simulated groundwater survey](code/geology05.R)','[simulated groundwater survey](gallery/geology.html)'),
 ('[symbol sheet](code/symbols.R)','[symbol sheet](gallery/symbols.html)'),
 ('The [Western Australian example](code/gallery07.R) compares the event with the results of both packages. Its right column shows','The right column of the [Western Australian example](gallery/linked-scientific.html) shows'),
 ('To reproduce the seven figures, first download the map layers with `zearth_data(10, layers = c("land", "rivers", "coast"), cache = "CACHE", download = TRUE)`. Then run `Rscript code/gallery05.R CACHE`, `Rscript code/geology05.R` and `Rscript code/symbols.R`. You will need **heatwaveR**, **heatwave3** and **vegan**, as well as the optional packages for maps and graphics.','Every figure in the [gallery](gallery/index.html) has its own R script. You will need **heatwaveR** for the heatwaves and **vegan** for the dune meadows, as well as the optional packages for maps and graphics.'),
]
text=(pkg/'GUIDE.md').read_text()
text=Path('source/start.md').read_text()+'\n'+text[text.index('## Four views of ocean temperature'):text.index('## Reproduce the gallery')]
text=re.sub(r'The \[comparison with other plotting libraries\].+','See the [design notes](design.html) for a comparison with other plotting packages.',text)
text=text.split(' See the [five-current figure]')[0]+('\n\n## Climate classes and sites'+text.split('## Climate classes and sites')[1])
text=text.replace('tools/review/guides21.R','gallery/depth-records.html').replace('tools/review/','code/').replace('man/figures/','img/')
text=text.replace('https://github.com/ajsmit/rzarr','https://ajsmit.github.io/rzarr-pages/')
text=text.replace('Install **sf** and **Shiny**, and run `source("code/explorer.R")` from the checkout.', 'Install **sf** and **Shiny**, run `source("code/explorer.R")` in your copy of the website repository, and then run `print(zstudio(example_session))`.')
package=json.loads(Path("source/package.json").read_text())
revision=package["revision"]
text=text.replace('@revision',revision)
text=text.replace('[worked example](code/projections.R)','[worked example](gallery/projections.html)')
for old,new in LINKS:
    assert text.count(old)==1,old
    text=text.replace(old,new)
text=text.replace("code/ocean.R","data/ocean.R").replace("[NEWS](NEWS.md)", "the package NEWS file")
text=text.replace("Use the [Agulhas exercise](code/agulhas-section.R) to compare the camera view with the sampled field and its colour limits.",
                  "Compare the surface and vertical sections in the [Agulhas ring example](gallery/agulhas-ring.html).")
with (pkg/"tools/policy/exports.csv").open() as src, Path("data/functions.csv").open("w") as out:
    index = csv.writer(out, lineterminator="\n")
    index.writerow(["function", "tier"])
    index.writerows(sorted((row["export"], row["tier"]) for row in csv.DictReader(src)))
text=text.replace("tools/policy/exports.csv","data/functions.csv")
Path("code/first-netcdf.R").write_text(f'# zplot version {package["version"]}\n' + (pkg/"tools/review/first-netcdf.R").read_text())
Path("data/ocean.R").write_bytes((pkg/"tools/review/ocean.R").read_bytes())
Path("img/hatch-styles.png").write_bytes((pkg/"man/figures/hatch-styles.png").read_bytes())
Path("img/grammar.png").write_bytes((pkg/"man/figures/grammar.png").read_bytes())
Path('source/guide.md').write_text(text.rstrip()+"\n")
subprocess.run(['Rscript','--vanilla','source/import.R'],check=True)
