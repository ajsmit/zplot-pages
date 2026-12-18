## Point marks in a pipe

With zplot 2.1.0.9029 or later, pipe a line or scatter panel from [`zplot()`](zplot.html)
into `zmark()` and omit `x` and `y` to mark every paired position. This also works with the site
scores from [`zordination()`](zordination.html), the temperature and salinity pairs from [`zts()`](zts.html),
and the frequencies and spectral densities from [`zspectrum()`](zspectrum.html). For a step
line from [`zstairs()`](zstairs.html), the pairs are the vertices of the steps. For a density
line from [`zdistribution()`](zdistribution.html), the pairs are positions on the estimated curve.
With zplot 2.1.0.9031 or later, interval and ribbon panels supply their central
estimates, and fitted panels supply the observations used for the fit.

Pipe a figure from [`zfigure()`](zfigure.html), [`zmosaic()`](zmosaic.html), [`zlayout()`](zlayout.html), [`zplate()`](zplate.html) or
[`zguide()`](zguide.html) into `zmark()` to apply the same point settings to each main
panel. The same rule applies to the scatter panels from [`zdiagnostics()`](zdiagnostics.html)
and the main scatter panel from [`zjoint()`](zjoint.html). Use [`ztarget()`](ztarget.html) to select
particular panels, including a scatter panel in a mixed layout such as
[`zpairs()`](zpairs.html). A faceted series from [`zplot()`](zplot.html) or [`zfacet()`](zfacet.html) also supplies
coordinates for each populated panel. After [`zinset()`](zinset.html), the host panel
supplies the point coordinates. Every selected panel must have paired positions. On a gridded
field, supply coordinates for the first set of stations. With zplot 2.1.0.9031
or later, one set of plotted stations can supply positions for labels and symbols.

Any intervening function that returns an eligible panel or figure can
precede `zmark()`, including [`zaxes()`](zaxes.html), [`zgroups()`](zgroups.html), [`zstyle()`](zstyle.html), [`zedit()`](zedit.html),
[`zlink()`](zlink.html) and [`zconvert()`](zconvert.html). After [`zpeaks()`](zpeaks.html), the points mark the retained
line vertices. Marks use the coordinates in the returned panel, including
converted measurement units. To vary the point settings between panels,
pipe each panel into `zmark()` before combining the panels.

[Compare shared and panel-specific point colours in Lesson 2](../tutorials/t02.html#panel-colours).
